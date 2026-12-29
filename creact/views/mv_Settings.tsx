import { h } from "../jsx";
import { Button } from "../components/mcontrol";
import { mv_Settings_Breakdown as Mv_Settings_Breakdown } from "./mv_Settings_Breakdown";
import { mv_Settings_Difficulty as Mv_Settings_Difficulty } from "./mv_Settings_Difficulty";
import { mv_Settings_Controls as Mv_Settings_Controls } from "./mv_Settings_Controls";
import { mv_Settings_Pronouns as Mv_Settings_Pronouns } from "./mv_Settings_Pronouns";
import type { Category } from "../types";

type Emit = (action: string, data?: Record<string, any>) => void;

type SettingsProps = {
  difficulty: string;
  difficultyIcons: Record<string, string>;
  difficultyData?: Record<string, any>;
  settingsTab?: string;
  scaling: any;
  settings: any;
  identity: any;
  saveKey: string;
  categories: Category[];
  emit: Emit;
};

export function mv_Settings({
  difficulty,
  difficultyIcons,
  difficultyData,
  settingsTab = "breakdown",
  scaling,
  settings,
  identity,
  saveKey,
  categories,
  emit,
}: SettingsProps) {
  const subviews = ["breakdown", "difficulty", "controls", "pronouns"] as const;
  return (
    <box style={{ backgroundColor: "transparent", padding: 16 }}>
      <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 6, paddingBottom: 6 }}>
        {subviews.map((tab) => (
          <Button
            key={tab}
            label={tab[0].toUpperCase() + tab.slice(1)}
            active={settingsTab === tab}
            onClick={() => emit("setSettingsTab", { value: tab })}
          />
        ))}
      </box>
      {settingsTab === "breakdown" && (
        <Mv_Settings_Breakdown
          difficulty={difficulty}
          difficultyIcons={difficultyIcons}
          scaling={scaling}
          settings={settings}
          categories={categories}
          emit={emit}
        />
      )}
      {settingsTab === "difficulty" && (
        <Mv_Settings_Difficulty
          difficulty={difficulty}
          difficultyIcons={difficultyIcons}
          difficultyData={difficultyData}
          settings={settings}
          emit={emit}
        />
      )}
      {settingsTab === "controls" && <Mv_Settings_Controls difficulty={difficulty} settings={settings} emit={emit} />}
      {settingsTab === "pronouns" && <Mv_Settings_Pronouns identity={identity} saveKey={saveKey} emit={emit} />}
    </box>
  );
}
