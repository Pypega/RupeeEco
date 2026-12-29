import { h } from "../jsx";
import { C, T } from "../theme";
import { Group, Heading } from "../components/mcontrol";
import { DifficultyButton } from "../components/mvisual_Rupee";
import { mtable_Progression as Mtable_Progression } from "../components/mtable_Progression";
import type { Category } from "../types";
import { DIFFICULTY_TINTS, difficultyLabel } from "../shared/settingsDifficulty";

type BreakdownProps = {
  difficulty: string;
  difficultyIcons: Record<string, string>;
  scaling: any;
  settings: any;
  categories: Category[];
  emit: (action: string, data?: Record<string, any>) => void;
};

function BreakdownRow({ label, value }: { label: string; value: any }) {
  return (
    <box style={{ flexDirection: "row", alignItems: "center", paddingY: 3, width: 220 }}>
      <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body, flexGrow: 1 }}>{label}</text>
      <text style={{ color: C.text, fontFamily: C.fontMono, fontSize: T.body, width: 48, textAlign: "right" }}>{String(value)}</text>
    </box>
  );
}

function ScalingSummary({ scaling }: { scaling: any }) {
  const items = [
    { label: "Total gain", value: (scaling.finalGain ?? 1).toFixed(2) },
    { label: "Total loss", value: (scaling.finalLoss ?? 1).toFixed(2) },
    { label: "Composition", value: "Additive / uncapped" },
  ];
  return (
    <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 24, paddingY: 4 }}>
      {items.map((item) => (
        <box key={item.label} style={{ flexDirection: "column", gap: 2, flexGrow: 1 }}>
          <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body }}>{item.label}</text>
          <text style={{ color: C.text, fontFamily: C.fontMono, fontSize: T.body }}>{item.value}</text>
        </box>
      ))}
    </box>
  );
}

export function mv_Settings_Breakdown({ difficulty, difficultyIcons, scaling, settings, categories, emit }: BreakdownProps) {
  const controlRows = [
    { label: "Broke death", value: settings.deathAtZeroRupees ? "On" : "Off" },
    { label: "New events", value: settings.newEventsLive ? "On" : "Off" },
    { label: "Rupee sound", value: settings.playRupeeSound ?? true ? "On" : "Off" },
  ];

  return (
    <box style={{ flexDirection: "column" }}>
      <box style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", gap: 24 }}>
        <box style={{ flexDirection: "column", width: 220, minHeight: 104 }}>
          <Heading label="Active difficulty" color={C.accent} />
          <DifficultyButton
            label={difficultyLabel(difficulty)}
            tint={DIFFICULTY_TINTS[difficulty] ?? "#d6b46a"}
            active={true}
            icon={difficultyIcons[difficulty]}
            onClick={() => emit("setSettingsTab", { value: "difficulty" })}
          />
        </box>
        <box style={{ flexDirection: "column", width: 300, minHeight: 104 }}>
          <Heading label="Configured controls" color={C.accent} />
          {controlRows.map((entry) => (
            <BreakdownRow key={entry.label} label={entry.label} value={entry.value} />
          ))}
        </box>
      </box>
      <Group title="Active Scaling">
        <ScalingSummary scaling={scaling} />
        <Mtable_Progression categories={categories} />
      </Group>
    </box>
  );
}
