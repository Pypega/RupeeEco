import { h } from "../jsx";
import { C, L, T } from "../theme";
import { Heading } from "../components/mcontrol";
import { UiCopy } from "../uiCopy";

export function mv_Intro({
  intro,
}: {
  intro: { description?: string; contact?: string; version?: string; author?: string };
}) {
  return (
    <box style={{ backgroundColor: "transparent", padding: L.viewPadding }}>
      <text style={{ color: C.text, fontFamily: C.fontBody, fontSize: T.heading, paddingY: 10 }}>
        {intro.description ?? UiCopy.intro.description}
      </text>
      <Heading label="About this mod" color={C.accent} />
      <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 28, paddingTop: 8 }}>
        <box style={{ flexDirection: "column", gap: 4 }}>
          <text style={{ color: C.buttonText, fontSize: T.body }}>
            Created by {intro.author ?? UiCopy.intro.author}
          </text>
        </box>
        <text style={{ color: C.buttonText, fontSize: T.body }}>
          Version {intro.version ?? UiCopy.intro.version}
        </text>
        <text style={{ color: C.buttonText, fontSize: T.body }}>
          {intro.contact ?? UiCopy.intro.contact}
        </text>
      </box>
    </box>
  );
}
