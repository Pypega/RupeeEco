import { h } from "../jsx";
import { C } from "../theme";
import { Heading, Button } from "../components/mcontrol";

export function mv_Import({
  profiles,
  emit,
}: {
  profiles: string[];
  emit: (action: string, data?: Record<string, any>) => void;
}) {
  return (
    <box style={{ backgroundColor: "transparent", padding: 16 }}>
      <Heading label="Import settings" color={C.gold} />
      <text style={{ color: C.dim }}>Statistics remain separate.</text>
      {profiles.map((item) => (
        <box key={item} style={{ flexDirection: "row", alignItems: "center", flexWrap: "wrap", gap: 8, paddingTop: 6, width: "100%" }}>
          <Button label="Import" frameWidth={104} onClick={() => emit("importSettings", { saveNo: item })} />
          <text style={{ color: C.text, fontFamily: C.fontBody, flexGrow: 1, flexShrink: 1, minWidth: 0 }}>{item}</text>
        </box>
      ))}
    </box>
  );
}
