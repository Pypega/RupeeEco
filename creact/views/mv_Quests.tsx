import { h } from "../jsx";
import { C, L, T } from "../theme";
import { Button } from "../components/mcontrol";
import type { Quest } from "../types";

export function mv_Quests({ quests }: { quests: Quest[] }) {
  const React = globalThis.__CREACT_REACT__;
  const [filter, setFilter] = React.useState("all");
  const visibleQuests = quests.filter(
    (quest) => filter === "all" || (filter === "completed" ? quest.completed : !quest.completed),
  );

  return (
    <box
      style={{
        flexDirection: "column",
        gap: 10,
        backgroundColor: "transparent",
        padding: 16,
      }}
    >
      <box
        style={{
          flexDirection: "row",
          alignItems: "center",
          flexWrap: "wrap",
          gap: L.actionGap,
          paddingBottom: 6,
        }}
      >
        <text style={{ color: C.dim, fontFamily: C.fontSerif, fontSize: T.body }}>Show</text>
        <Button compact frameWidth={80} label="All" active={filter === "all"} onClick={() => setFilter("all")} />
        <Button
          compact
          frameWidth={132}
          label="Completed"
          active={filter === "completed"}
          onClick={() => setFilter("completed")}
        />
        <Button
          compact
          frameWidth={132}
          label="Incomplete"
          active={filter === "incomplete"}
          onClick={() => setFilter("incomplete")}
        />
      </box>
      {visibleQuests.map((quest) => (
        <box key={quest.id}>
          <box style={{ flexDirection: "column", gap: L.sectionGap }}>
            <box style={{ flexDirection: "row", alignItems: "center", gap: L.rowGap }}>
              <text style={{ color: C.gold, fontFamily: C.fontDisplay, fontSize: T.lead }}>
                {quest.completed ? quest.name : "???"}
              </text>
              <text
                style={{
                  color: quest.completed ? C.accent : C.dim,
                  fontFamily: C.fontSerif,
                  fontSize: T.body,
                }}
              >
                {quest.completed ? "Completed" : "Incomplete"}
              </text>
            </box>
            {quest.completed ? (
              <box style={{ flexDirection: "column", gap: 5 }}>
                <text style={{ color: C.text, fontFamily: C.fontBody, fontSize: T.body }}>
                  {quest.description}
                </text>
                <box style={{ flexDirection: "row", gap: L.rowGap, paddingY: L.rowPaddingY }}>
                  <text style={{ color: C.dim, fontSize: T.body }}>Reward</text>
                  <text style={{ color: C.buttonText, fontSize: T.body }}>{quest.reward}</text>
                </box>
              </box>
            ) : (
              <box style={{ flexDirection: "column", gap: 5 }}>
                <text style={{ color: C.dim, fontFamily: C.fontSerif, fontSize: T.body }}>
                  Hint
                </text>
                <text style={{ color: C.gold, fontFamily: C.fontBody, fontSize: T.body }}>
                  {quest.hint}
                </text>
              </box>
            )}
          </box>
        </box>
      ))}
      {visibleQuests.length === 0 && (
        <text style={{ color: C.dim, fontSize: T.body }}>No quests match this filter.</text>
      )}
    </box>
  );
}
