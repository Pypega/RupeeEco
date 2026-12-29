import { h } from "../jsx";
import { Group, Button } from "../components/mcontrol";

function FontSample({ family, label, weight = 400 }: { family: string; label: string; weight?: number }) {
  return (
    <text style={{ color: "#eee8d4", fontFamily: family, fontSize: 16, fontWeight: weight }}>
      {label}: Rupee Eco / Compare Difficulties / 1.60
    </text>
  );
}

export function mv_Fonts() {
  const React = globalThis.__CREACT_REACT__;
  const [selectedFont, setSelectedFont] = React.useState("Raleway-Variable");

  return (
    <box style={{ backgroundColor: "transparent", padding: 16 }}>
      <Group title="Font preview">
        <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 6, paddingBottom: 6 }}>
          {["Raleway-Variable", "GeistMono-Regular", "CinzelDecorative-Black", "GameCube", "Default-Regular"].map((font) => (
            <Button
              key={font}
              label={font}
              compact
              active={selectedFont === font}
              secondary={selectedFont !== font}
              onClick={() => setSelectedFont(font)}
            />
          ))}
        </box>
        <box style={{ flexDirection: "column", gap: 4 }}>
          {selectedFont === "Raleway-Variable" && (
            <box style={{ flexDirection: "column", gap: 4 }}>
              <FontSample family="Raleway-Variable" label="300 Light" weight={300} />
              <FontSample family="Raleway-Variable" label="400 Regular" />
              <FontSample family="Raleway-Variable" label="600 Semibold" weight={600} />
              <FontSample family="Raleway-Variable" label="700 Bold" weight={700} />
              <FontSample family="Raleway-Variable" label="900 Black" weight={900} />
            </box>
          )}
          {selectedFont === "GeistMono-Regular" && (
            <box style={{ flexDirection: "column", gap: 4 }}>
              <FontSample family="GeistMono-Regular" label="400 Regular" />
              <FontSample family="GeistMono-Regular" label="700 Bold" weight={700} />
            </box>
          )}
          {selectedFont === "CinzelDecorative-Black" && (
            <box style={{ flexDirection: "column", gap: 4 }}>
              <FontSample family="CinzelDecorative-Black" label="400 Regular" />
              <FontSample family="CinzelDecorative-Black" label="700 Bold" weight={700} />
              <FontSample family="CinzelDecorative-Black" label="900 Black" weight={900} />
            </box>
          )}
          {selectedFont === "GameCube" && <FontSample family="GameCube" label="400 Regular" />}
          {selectedFont === "Default-Regular" && <FontSample family="Default-Regular" label="400 Regular" />}
        </box>
      </Group>
    </box>
  );
}
