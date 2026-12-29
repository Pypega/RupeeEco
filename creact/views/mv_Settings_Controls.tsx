import { h } from "../jsx";
import { C, T } from "../theme";
import { Group, Button } from "../components/mcontrol";

type ControlsProps = {
  difficulty: string;
  settings: any;
  emit: (action: string, data?: Record<string, any>) => void;
};

export function mv_Settings_Controls({ difficulty, settings, emit }: ControlsProps) {
  return (
    <box style={{ flexDirection: "column" }}>
      <Group title="Controls">
      <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 6, paddingTop: 4 }}>
        {difficulty === "silver" ? (
          <box style={{ height: 42, paddingX: 12, justifyContent: "center", borderWidth: 1, borderColor: C.border, backgroundColor: C.card }}>
            <text style={{ color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata }}>Broke death: ON (locked on Silver)</text>
          </box>
        ) : <Button
          label={`Broke death: ${settings.deathAtZeroRupees ? "ON" : "OFF"}`}
          frameWidth={195}
          active={Boolean(settings.deathAtZeroRupees)}
          onClick={() =>
            emit("setSetting", {
              key: "deathAtZeroRupees",
              value: !settings.deathAtZeroRupees,
            })
          }
        />}
        <Button
          label={`New events: ${settings.newEventsLive ? "ON" : "OFF"}`}
          frameWidth={195}
          active={Boolean(settings.newEventsLive)}
          onClick={() =>
            emit("setSetting", {
              key: "newEventsLive",
              value: !settings.newEventsLive,
            })
          }
        />
        <Button
          label={`Rupee sound: ${(settings.playRupeeSound ?? true) ? "ON" : "OFF"}`}
          frameWidth={205}
          active={Boolean(settings.playRupeeSound ?? true)}
          onClick={() =>
            emit("setSetting", {
              key: "playRupeeSound",
              value: !(settings.playRupeeSound ?? true),
            })
          }
        />
        <Button
          label={`Dev Tools: ${settings.devTools === true ? "ON" : "OFF"}`}
          frameWidth={195}
          active={settings.devTools === true}
          onClick={() => emit("setSetting", { key: "devTools", value: settings.devTools !== true })}
        />
        <Button
          label={`Diagnostic log: ${settings.diagnosticLogging === true ? "ON" : "OFF"}`}
          frameWidth={220}
          active={settings.diagnosticLogging === true}
          onClick={() => emit("setSetting", { key: "diagnosticLogging", value: settings.diagnosticLogging !== true })}
        />
      </box>
      <text style={{ color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata }}>
        Diagnostic log includes nearby actor snapshots. The game log remains active.
      </text>
      </Group>
    </box>
  );
}
