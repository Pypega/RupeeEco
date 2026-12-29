import { h } from "../jsx";
import { C, L, T, compactLayout } from "../theme";
import { renderInlineText } from "../components/mTextTagHighlighting";
import { Button, Group } from "../components/mcontrol";
import { SoundBox } from "../components/uiSound";
import type { Character, StoryChapter, StoryEntry } from "../types";

type StoryProps = {
  chapters: StoryChapter[];
  characters: Character[];
};

function canonLabel(entry: StoryEntry) {
  return entry.canon ? "Canon" : "Not Canon";
}

function importanceLabel(entry: StoryEntry) {
  return entry.importance === "main" ? "Main Quest" : "Side Story";
}

const CHARACTER_PAGE_SIZE = 8;

export function mv_Story({ chapters, characters }: StoryProps) {
  const React = globalThis.__CREACT_REACT__;
  const compact = compactLayout();
  const [view, setView] = React.useState<"chapters" | "characters">("chapters");
  const [chapterIndex, setChapterIndex] = React.useState(0);
  const [selectedEntry, setSelectedEntry] = React.useState<string | null>(null);
  const [selectedCharacterId, setSelectedCharacterId] = React.useState<string | null>(null);
  const [selectedSegmentId, setSelectedSegmentId] = React.useState<string | null>(null);
  const [hoveredCharacterId, setHoveredCharacterId] = React.useState(null);
  const [characterPage, setCharacterPage] = React.useState(0);
  const chapter = chapters[chapterIndex];
  const selected = chapter?.entries.find((entry) => entry.id === selectedEntry && entry.completed);
  const selectedCharacter = (characters ?? []).find((character) => character.id === selectedCharacterId) ?? null;
  const selectedSegment = selectedCharacter?.segments.find((segment) => segment.id === selectedSegmentId && segment.completed) ?? null;
  const characterPageCount = Math.max(1, Math.ceil(characters.length / CHARACTER_PAGE_SIZE));
  const currentCharacterPage = Math.min(characterPage, characterPageCount - 1);
  const visibleCharacters = characters.slice(
    currentCharacterPage * CHARACTER_PAGE_SIZE,
    (currentCharacterPage + 1) * CHARACTER_PAGE_SIZE,
  );

  React.useEffect(() => {
    if (chapterIndex >= chapters.length) {
      setChapterIndex(Math.max(0, chapters.length - 1));
    }
    if (selectedEntry && !chapters.some((item) => item.entries.some((entry) => entry.id === selectedEntry && entry.completed))) {
      setSelectedEntry(null);
    }
  }, [chapters, chapterIndex, selectedEntry]);

  React.useEffect(() => {
    if (selectedCharacterId && !characters.some((character) => character.id === selectedCharacterId && character.known)) {
      setSelectedCharacterId(null);
      setSelectedSegmentId(null);
    }
  }, [characters, selectedCharacterId]);

  React.useEffect(() => {
    if (characterPage >= characterPageCount) {
      setCharacterPage(characterPageCount - 1);
    }
  }, [characterPage, characterPageCount]);

  const switchView = (nextView: "chapters" | "characters") => {
    setView(nextView);
    setSelectedEntry(null);
    setSelectedCharacterId(null);
    setSelectedSegmentId(null);
    setCharacterPage(0);
  };

  if (!chapters.length && !characters.length) {
    return (
      <box style={{ flexDirection: "column", padding: 16 }}>
        <Group title="Story" />
        <text style={{ color: C.dim, fontFamily: C.fontBody, fontSize: T.body }}>No story entries yet.</text>
      </box>
    );
  }

  return (
    <box style={{ flexDirection: "column", alignItems: "stretch", padding: L.viewPadding, gap: L.sectionGap, width: "100%" }}>
      <box style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "center", justifyContent: "space-between", width: "100%", gap: L.actionGap, flexShrink: 0 }}>
        <box style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: 4, flexShrink: 0 }}>
          {(["Chapters", "Characters"] as const).map((tab) => {
            const isCurrent = (tab === "Chapters" && view === "chapters") || (tab === "Characters" && view === "characters");
            const next = tab === "Chapters" ? "chapters" : "characters";
            return <Button key={tab} label={tab} active={isCurrent} onClick={() => switchView(next)} />;
          })}
        </box>
        <box style={{ flexDirection: "row", alignItems: "center", justifyContent: "center", flexGrow: 1, flexShrink: 1 }}>
          {view === "chapters" && chapter?.name && (
            <text style={{ color: C.buttonText, fontFamily: C.fontSerif, fontSize: T.metadata, fontWeight: 600, textAlign: "center" }}>{chapter.name}</text>
          )}
        </box>
        <box style={{ flexDirection: "row", alignItems: "center", justifyContent: "flex-end", gap: L.actionGap, flexShrink: 0 }}>
          {view === "chapters" && selected && <Button label="Return" secondary onClick={() => setSelectedEntry(null)} />}
          {view === "characters" && selectedCharacter && <Button label="Return" secondary onClick={() => setSelectedCharacterId(null)} />}
          {view === "characters" && !selectedCharacter && characterPageCount > 1 && (
            <box style={{ flexDirection: "row", alignItems: "center", gap: L.actionGap, flexShrink: 0 }}>
              <Button
                label="Previous"
                secondary
                compact
                onClick={() => setCharacterPage(Math.max(0, currentCharacterPage - 1))}
              />
              <text style={{ color: C.dim, fontFamily: C.fontSerif, fontSize: T.metadata }}>
                {currentCharacterPage + 1} / {characterPageCount}
              </text>
              <Button
                label="Next"
                secondary
                compact
                onClick={() => setCharacterPage(Math.min(characterPageCount - 1, currentCharacterPage + 1))}
              />
            </box>
          )}
        </box>
      </box>

      {view === "chapters" && (
        <box style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: L.actionGap }}>
          <text style={{ color: C.dim, fontFamily: C.fontSerif, fontSize: T.metadata }}>Chapter:</text>
          {chapters.map((item, index) => (
            <SoundBox
              key={String(item.chapter)}
              role="button"
              onClick={() => {
                setChapterIndex(index);
                setSelectedEntry(null);
              }}
              style={{ paddingX: 4, paddingY: 2 }}
            >
              <text style={{ color: chapterIndex === index ? C.gold : C.dim, fontFamily: C.fontSerif, fontSize: T.body, fontWeight: chapterIndex === index ? 700 : 400 }}>
                {item.chapter}
              </text>
            </SoundBox>
          ))}
        </box>
      )}

      {view === "chapters" && (
        <>
          {selected ? (
            <box style={{ flexDirection: "column", alignItems: "stretch", gap: L.rowGap, width: "100%", maxWidth: 1000 }}>
              <text style={{ color: C.text, fontFamily: C.fontSerif, fontSize: 28, textAlign: "left" }}>{selected.title}</text>
              <box style={{ flexDirection: "row", alignItems: "center", justifyContent: "flex-start", gap: L.actionGap }}>
                <text style={{ color: C.dim, fontFamily: C.fontBody, fontSize: T.body, textAlign: "left" }}>
                  {canonLabel(selected)}
                </text>
                <text style={{ color: "#c0bdab", fontFamily: C.fontBody, fontSize: T.body, textAlign: "left" }}>
                  {importanceLabel(selected)}
                </text>
              </box>
              <box style={{ flexDirection: "column", alignItems: "stretch", gap: L.rowGap, width: "100%" }}>
                {selected.sections?.map((section, index) => (
                  <box
                    key={`${selected.id}-section-${index}`}
                    style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", width: "100%" }}
                  >
                    {renderInlineText(section.details, {
                      color: section.completed ? "#f3eedf" : C.dim,
                      fontFamily: C.fontBody,
                      fontSize: 21,
                      lineHeight: 1.4,
                    })}
                  </box>
                ))}
              </box>
            </box>
          ) : (
            <box style={{ flexDirection: "column", alignItems: "stretch", width: "100%" }}>
              {chapter?.entries.map((entry, entryIndex) => (
                <box key={entry.id} style={{ flexDirection: "column", alignItems: "stretch", width: "100%" }}>
                  <SoundBox
                    role={entry.completed ? "button" : undefined}
                    onClick={entry.completed ? () => setSelectedEntry(entry.id) : undefined}
                    style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: L.rowGap, paddingY: L.rowGap, width: "100%" }}
                  >
                    <text style={{ color: C.dim, fontFamily: C.fontSerif, fontSize: T.metadata, width: 36, textAlign: "left" }}>{String(entry.entry).padStart(2, "0")}</text>
                    <text style={{ color: entry.completed ? C.text : C.dim, fontFamily: C.fontSerif, fontSize: T.body, flexGrow: 1, textAlign: "left" }}>
                      {entry.title}
                    </text>
                    <text style={{ color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata, width: 100, textAlign: "left" }}>
                      {canonLabel(entry)}
                    </text>
                    <text style={{ color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata, width: 116, textAlign: "left" }}>
                      {importanceLabel(entry)}
                    </text>
                  </SoundBox>
                  {entryIndex < (chapter?.entries.length ?? 0) - 1 && (
                    <box style={{ height: 1, width: "100%", backgroundColor: C.border }} />
                  )}
                </box>
              ))}
            </box>
          )}
        </>
      )}

      {view === "characters" && (
        <>
          {selectedCharacter ? (
            <box style={{ position: "relative", flexDirection: "column", alignItems: "stretch", gap: L.rowGap, width: "100%", maxWidth: 1000 }}>
              <box style={{ flexDirection: "column", gap: L.sectionGap }}>
                <text style={{ color: C.text, fontFamily: C.fontSerif, fontSize: 28 }}>{selectedCharacter.name}</text>
                <box style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", width: "100%" }}>
                  {renderInlineText(selectedCharacter.description, { color: C.text, fontFamily: C.fontBody, fontSize: 20 })}
                </box>
                <box style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", width: "100%" }}>
                  {renderInlineText(selectedCharacter.relevance, { color: C.dim, fontFamily: C.fontBody, fontSize: 20 })}
                </box>
              </box>
              <box style={{ height: 1, width: "100%", backgroundColor: C.border, marginTop: L.sectionGap, marginBottom: L.sectionGap }} />
              <box style={{ flexDirection: "column", alignItems: "stretch", gap: L.sectionGap, width: "100%" }}>
                {selectedCharacter.segments.map((segment) => (
                  <SoundBox
                    key={segment.id}
                    role={segment.completed ? "button" : undefined}
                    onClick={segment.completed ? () => setSelectedSegmentId(selectedSegmentId === segment.id ? null : segment.id) : undefined}
                    style={{ flexDirection: "column", alignItems: "stretch", gap: 4, paddingY: 6, width: "100%" }}
                  >
                    <text style={{ color: segment.completed ? C.text : C.dim, fontFamily: C.fontSerif, fontSize: T.body, textAlign: "left" }}>
                      {segment.title}
                    </text>
                    {selectedSegmentId === segment.id && segment.completed && segment.details && (
                      <box style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", width: "100%" }}>
                        {renderInlineText(segment.details, { color: C.text, fontFamily: C.fontBody, fontSize: 20, textAlign: "left" })}
                      </box>
                    )}
                  </SoundBox>
                ))}
              </box>
            </box>
          ) : (
            <box style={{ flexDirection: "column", alignItems: "stretch", gap: L.rowGap, width: "100%" }}>
              <box style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "stretch", gap: L.rowGap, width: "100%" }}>
                {visibleCharacters.map((character, characterIndex) => (
                  <SoundBox
                    key={character.id}
                    role={character.known ? "button" : undefined}
                    onClick={character.known ? () => {
                      setSelectedCharacterId(character.id);
                      setSelectedSegmentId(null);
                    } : undefined}
                    onPointerEnter={character.known ? () => setHoveredCharacterId(character.id) : undefined}
                    onPointerLeave={character.known ? () => setHoveredCharacterId(null) : undefined}
                    style={{
                      flexDirection: "column",
                      width: compact ? "47%" : "23.5%",
                      minHeight: 212,
                      backgroundColor: hoveredCharacterId === character.id ? C.panel : C.card,
                      borderColor: hoveredCharacterId === character.id ? C.gold : C.border,
                      borderWidth: 1,
                      borderRadius: 0,
                    }}
                  >
                    <box style={{ height: 168, width: "100%", backgroundColor: C.panel }} />
                    <box style={{ flexDirection: "row", alignItems: "center", gap: L.actionGap, paddingX: L.rowGap, paddingY: L.actionGap, flexWrap: "wrap" }}>
                      <text style={{ color: C.dim, fontFamily: C.fontSerif, fontSize: T.metadata, width: 28, textAlign: "left" }}>
                        {String(currentCharacterPage * CHARACTER_PAGE_SIZE + characterIndex + 1).padStart(2, "0")}
                      </text>
                      <text style={{ color: character.known ? C.text : C.dim, fontFamily: C.fontSerif, fontSize: T.metadata, fontWeight: character.known ? 700 : 400, textAlign: "left", flexGrow: 1 }}>
                        {character.known ? character.name : "???"}
                      </text>
                    </box>
                  </SoundBox>
                ))}
              </box>
            </box>
          )}
        </>
      )}
    </box>
  );
}
