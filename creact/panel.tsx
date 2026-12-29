import type { ModUiPanelProps } from "Courage.ModUi";
import { h } from "./jsx";
import { C, L, T } from "./theme";
import type { Settings, Danger, Save, Scaling, Category, Quest, Discovery, Character } from "./types";
import { Button } from "./components/mcontrol";
import { mv_Intro as Mv_Intro } from "./views/mv_Intro";
import { mv_Quests as Mv_Quests } from "./views/mv_Quests";
import { mv_Stats as Mv_Stats } from "./views/mv_Stats";
import { mv_Settings as Mv_Settings } from "./views/mv_Settings";
import { mv_Import as Mv_Import } from "./views/mv_Import";
import { mv_Debug as Mv_Debug } from "./views/mv_Debug";
import { mv_Discovery as Mv_Discovery } from "./views/mv_Discovery";
import { mv_Fonts as Mv_Fonts } from "./views/mv_Fonts";
import { mv_Story as Mv_Story } from "./views/mv_Story";

export function Panel({ state, emit }: ModUiPanelProps) {
  const settings = (state.settings ?? {}) as Settings;
  const devTools = settings.devTools === true;
  const requestedTab = state.tab ?? "intro";
  const tab = !devTools && ["story", "flags", "debug", "fonts"].includes(requestedTab) ? "intro" : requestedTab;
  const danger = (state.danger ?? {}) as Danger;
  const scaling = (state.scaling ?? {}) as Scaling;
  const save = (state.save ?? {}) as Save;
  const categories = (state.progressionCategories ?? []) as Category[];
  const quests = (state.quests ?? []) as Quest[];
  const profiles = (state.saveProfiles ?? []) as string[];
  const difficultyIcons = (state.difficultyIcons ?? {}) as Record<string, string>;
  const difficultyData = (state.difficultyData ?? {}) as Record<string, any>;
  const difficulty = state.difficulty ?? "normal";
  const settingsTab = state.settingsTab ?? "breakdown";
  const discovery = (state.discovery ?? {}) as Discovery;
  const stats = state.stats ?? {};
  const global = state.globalStats ?? {};
  const sourceBreakdown = state.sourceBreakdown ?? [];
  const story = state.story ?? [];
  const characters = (state.characters ?? []) as Character[];
  const nav = ["intro", "quests", "stats", "settings", "import"];
  if (devTools) nav.push("story", "flags", "debug", "fonts");
  const setTab = (value: string) => emit("setTab", { value });
  const body =
    tab === "intro" ? (
      <Mv_Intro intro={state.intro ?? {}} />
    ) : tab === "story" ? (
      <Mv_Story chapters={story} characters={characters} />
    ) : tab === "quests" ? (
      <Mv_Quests quests={quests} />
    ) : tab === "stats" ? (
      <Mv_Stats stats={stats} global={global} sourceBreakdown={sourceBreakdown} emit={emit} />
    ) : tab === "settings" ? (
      <Mv_Settings
        difficulty={difficulty}
        difficultyIcons={difficultyIcons}
        difficultyData={difficultyData}
        settingsTab={settingsTab}
        scaling={scaling}
        settings={settings}
        identity={state.identity ?? {}}
        saveKey={`${save.fileNo ?? ""}:${save.fileName ?? ""}`}
        categories={categories}
        emit={emit}
      />
    ) : tab === "flags" ? (
      <Mv_Discovery discovery={discovery} emit={emit} />
    ) : tab === "import" ? (
      <Mv_Import profiles={profiles} emit={emit} />
    ) : tab === "debug" ? (
      <Mv_Debug emit={emit} />
    ) : tab === "fonts" ? (
      <Mv_Fonts />
    ) : (
      <Mv_Intro intro={state.intro ?? {}} />
    );
  return (
    <box
      key={tab}
      style={{
        flexDirection: "column",
        padding: L.viewPadding,
        gap: 10,
        backgroundColor: "transparent",
        width: "100%",
        fontFamily: C.fontBody,
      }}
    >
      <box style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: L.rowGap }}>
        <box style={{ flexDirection: "row", alignItems: "center", flexWrap: "wrap", gap: L.actionGap }}>
          {nav.map((item) => (
            <Button
              key={item}
              label={item[0].toUpperCase() + item.slice(1)}
              frameWidth={104}
              active={tab === item}
              onClick={() => setTab(item)}
            />
          ))}
        </box>
        <box style={{ flexDirection: "row", alignItems: "center", gap: L.actionGap }}>
          <box style={{ width: 1, height: 24, backgroundColor: C.border }} />
          <text style={{ color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata }}>
            {save.active ? "Active save" : "No active save"}
          </text>
        </box>
      </box>
      <box style={{ flexDirection: "column", width: "100%" }}>{body}</box>
    </box>
  );
}

globalThis.__cr_mod_register("idRupeeEco", { Panel, title: "Rupee Eco" });
