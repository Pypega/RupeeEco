import { h } from "../jsx";
import { C, T, compactLayout } from "../theme";
import { Group, Button } from "../components/mcontrol";

type PronounValues = Record<string, string>;
type IdentityState = {
  active?: boolean;
  mode?: string;
  custom?: PronounValues;
  presets?: Record<string, PronounValues>;
};

type PronounsProps = {
  identity: IdentityState;
  saveKey: string;
  emit: (action: string, data?: Record<string, any>) => void;
};

const modes = ["male", "female", "neutral", "custom"];
const labels: Record<string, string> = {
  subject: "Subject",
  object: "Object",
  possessive_adjective: "Possessive adjective",
  possessive_pronoun: "Possessive pronoun",
  reflexive: "Reflexive",
};
const fields = ["subject", "object", "possessive_adjective", "possessive_pronoun", "reflexive"];
const maxBytes = 32;

function byteLength(value: string) {
  return Array.from(value).reduce((length, character) => {
    const code = character.codePointAt(0) ?? 0;
    return length + (code <= 0x7f ? 1 : code <= 0x7ff ? 2 : code <= 0xffff ? 3 : 4);
  }, 0);
}

function valueFor(identity: IdentityState, customValues: PronounValues, mode: string, field: string) {
  if (mode === "custom") return customValues[field] ?? "-";
  return identity.presets?.[mode]?.[field] ?? "-";
}

export function mv_Settings_Pronouns({ identity, saveKey, emit }: PronounsProps) {
  const React = globalThis.__CREACT_REACT__;
  const [mode, setMode] = React.useState(identity.mode ?? "male");
  const [customValues, setCustomValues] = React.useState(identity.custom ?? {});
  const [selectedField, setSelectedField] = React.useState(fields[0]);
  const [error, setError] = React.useState("");
  const [focused, setFocused] = React.useState(false);
  const inputRef = React.useRef<number | null>(null);
  const capturing = React.useRef(false);
  const compact = compactLayout();
  const custom = identity.custom;
  React.useEffect(() => setMode(identity.mode ?? "male"), [identity.mode, identity.active, saveKey]);
  React.useEffect(() => {
    setCustomValues(custom ?? {});
    setError("");
  }, [identity.active, saveKey, custom?.subject, custom?.object, custom?.possessive_adjective, custom?.possessive_pronoun, custom?.reflexive]);
  React.useEffect(() => setFocused(false), [identity.active, saveKey, mode]);
  React.useEffect(() => () => {
    if (capturing.current) {
      capturing.current = false;
      emit("capturePronounText", { active: false });
      globalThis.__cr_native?.setFocus(0);
    }
  }, [identity.active, saveKey, mode]);

  const selectMode = (option: string) => {
    setMode(option);
    setError("");
    if (identity.active && option !== "custom") {
      emit("savePronouns", { mode: option, custom: customValues });
    }
  };
  const append = (character: string) => {
    const next = (customValues[selectedField] ?? "") + character;
    if (byteLength(next) > maxBytes) {
      setError("Each value must be at most 32 UTF-8 bytes.");
      return;
    }
    setCustomValues({ ...customValues, [selectedField]: next });
    setError("");
  };
  const erase = () => {
    setCustomValues({ ...customValues, [selectedField]: Array.from(customValues[selectedField] ?? "").slice(0, -1).join("") });
    setError("");
  };
  const focusInput = () => {
    if (!globalThis.__cr_native || typeof globalThis.__cr_native.setFocus !== "function" || inputRef.current === null) {
      setError("Text input is unavailable.");
      return;
    }
    globalThis.__cr_native.setFocus(inputRef.current);
  };
  const save = () => {
    if (!identity.active) return;
    if (fields.some((field) => !(customValues[field] ?? "").trim() || byteLength(customValues[field] ?? "") > maxBytes || /[\x00-\x1f\x7f]/.test(customValues[field] ?? ""))) {
      setError("Enter all five values; each must be at most 32 UTF-8 bytes.");
      return;
    }
    emit("savePronouns", { mode, custom: customValues });
    setError("");
  };

  return (
    <box style={{ flexDirection: "column" }}>
      <Group title="Pronoun preference">
        <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 6 }}>
          {modes.map((option) => (
            <Button
              key={option}
              label={option[0].toUpperCase() + option.slice(1)}
              active={mode === option}
              onClick={() => selectMode(option)}
            />
          ))}
        </box>
        {(!identity.active || mode === "custom") && <text style={{ color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata }}>
          {!identity.active
            ? "Open an active save to store pronouns."
            : "Select a form and type, then save all five values. Use the Backspace button to delete."}
        </text>}
      </Group>
      <box style={{ width: "100%", maxWidth: 720 }}>
        <Group title="Comparison">
          {!compact && (
            <box style={{ flexDirection: "row", paddingY: 3 }}>
              <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body, flexGrow: 1 }}>Form</text>
              {modes.map((option) => (
                <text key={option} style={{ color: option === mode ? C.accent : C.dim, fontFamily: C.fontMono, fontSize: T.metadata, width: 92, textAlign: "center" }}>
                  {option[0].toUpperCase() + option.slice(1)}
                </text>
              ))}
            </box>
          )}
          {fields.map((field) => (
            <box key={field} style={{ flexDirection: compact ? "column" : "row", paddingY: 3 }}>
              <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body, flexGrow: 1 }}>{labels[field]}</text>
              <box style={{ flexDirection: "row", flexWrap: "wrap", width: compact ? "100%" : undefined }}>
                {modes.map((option) => (
                  <text key={option} style={{ color: option === mode ? C.text : C.dim, fontFamily: C.fontMono, fontSize: T.metadata, width: compact ? "25%" : 92, textAlign: "center" }}>
                    {compact ? `${option[0].toUpperCase()}: ` : ""}{valueFor(identity, customValues, option, field)}
                  </text>
                ))}
              </box>
            </box>
          ))}
        </Group>
      </box>
      {mode === "custom" && identity.active && (
        <Group title="Edit custom pronouns">
          <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 6 }}>
            {fields.map((field) => (
              <Button key={field} compact label={labels[field]} active={selectedField === field} onClick={() => setSelectedField(field)} />
            ))}
          </box>
          <text style={{ color: C.text, fontFamily: C.fontMono, fontSize: T.body }}>
            {labels[selectedField]}: {customValues[selectedField] ?? ""} ({byteLength(customValues[selectedField] ?? "")}/{maxBytes} bytes)
          </text>
          <box style={{ flexDirection: "row", alignItems: "center", flexWrap: "wrap", gap: 6 }}>
            <box
              onClick={focusInput}
              style={{ width: 280, minWidth: 160, maxWidth: 420, flexGrow: 1, flexShrink: 1, height: 38, paddingX: 8, borderWidth: 1,
                borderColor: focused ? C.accent : C.border, backgroundColor: C.card }}
            >
              <textinput
                ref={inputRef}
                value={customValues[selectedField] ?? ""}
                caretPos={(customValues[selectedField] ?? "").length}
                focused={focused}
                placeholder="Click here to type"
                style={{ width: "100%", height: "100%", color: C.text, fontFamily: C.fontMono, fontSize: T.body }}
                onFocus={() => {
                  setFocused(true);
                  if (!capturing.current) {
                    capturing.current = true;
                    emit("capturePronounText", { active: true });
                  }
                }}
                onBlur={() => {
                  setFocused(false);
                  if (capturing.current) {
                    capturing.current = false;
                    emit("capturePronounText", { active: false });
                  }
                }}
                onTextInput={(event: { text: string }) => append(event.text)}
                onKeyDown={(event: { key: string }) => {
                  if (event.key === "Backspace") erase();
                  else if (event.key === "Return" || event.key === "Enter" || event.key === "KeypadEnter" || event.key === "Escape") {
                    globalThis.__cr_native?.setFocus(0);
                  }
                }}
              />
            </box>
            <Button compact label="Backspace" onClick={erase} />
            <Button compact label="Clear" onClick={() => {
              setCustomValues({ ...customValues, [selectedField]: "" });
              setError("");
            }} />
          </box>
          {error !== "" && <text style={{ color: C.danger, fontFamily: C.fontBody, fontSize: T.metadata }}>{error}</text>}
          <Button label="Save custom pronouns" frameWidth={240} onClick={save} />
        </Group>
      )}
    </box>
  );
}
