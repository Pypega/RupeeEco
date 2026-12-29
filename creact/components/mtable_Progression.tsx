import { h } from "../jsx";
import { C, T, compactLayout } from "../theme";
import type { Category } from "../types";

export function mtable_Progression({ categories }: { categories: Category[] }) {
  if (compactLayout()) {
    return (
      <box style={{ flexDirection: "column", gap: 8 }}>
        {categories.map((item) => (
          <box key={item.category} style={{ flexDirection: "column", gap: 2 }}>
            <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body }}>{item.category} ({item.units})</text>
            <text style={{ color: C.text, fontFamily: C.fontMono, fontSize: T.metadata }}>
              Gain/unit {(item.gainByUnit ?? 0).toFixed(2)} | Total {(item.totalGain ?? 1).toFixed(2)}
            </text>
            <text style={{ color: C.text, fontFamily: C.fontMono, fontSize: T.metadata }}>
              Loss/unit {(item.lossByUnit ?? 0).toFixed(2)} | Total {(item.totalLoss ?? 1).toFixed(2)}
            </text>
          </box>
        ))}
      </box>
    );
  }
  const widths = ["30%", "10%", "15%", "15%", "15%", "15%"];
  const cell = (value: string | number, index: number, color = C.text, header = false) => (
    <text
      style={{
        color,
        width: widths[index],
        textAlign: index === 0 ? "left" : "center",
        fontFamily: header || index === 0 ? C.fontBody : C.fontMono,
        fontSize: header ? T.metadata : T.body,
        fontWeight: header ? 600 : 400,
      }}
    >
      {String(value)}
    </text>
  );
  return (
    <box style={{ flexDirection: "column", gap: 4, width: "100%", maxWidth: 1100 }}>
      <box style={{ flexDirection: "row" }}>
        <box style={{ width: "40%" }} />
        <text style={{ width: "30%", textAlign: "center", color: C.buttonText, fontFamily: C.fontBody, fontSize: T.metadata, fontWeight: 600 }}>Per unit</text>
        <text style={{ width: "30%", textAlign: "center", color: C.buttonText, fontFamily: C.fontBody, fontSize: T.metadata, fontWeight: 600 }}>Total</text>
      </box>
      <box style={{ flexDirection: "row" }}>
        {cell("Category", 0, C.buttonText, true)}
        {cell("Units", 1, C.buttonText, true)}
        {cell("Gain", 2, C.buttonText, true)}
        {cell("Loss", 3, C.buttonText, true)}
        {cell("Gain", 4, C.buttonText, true)}
        {cell("Loss", 5, C.buttonText, true)}
      </box>
      {categories.map((item) => (
        <box key={item.category} style={{ flexDirection: "row" }}>
          {cell(item.category, 0)}
          {cell(item.units, 1, C.dim)}
          {cell((item.gainByUnit ?? 0).toFixed(2), 2)}
          {cell((item.lossByUnit ?? 0).toFixed(2), 3)}
          {cell((item.totalGain ?? 1).toFixed(2), 4)}
          {cell((item.totalLoss ?? 1).toFixed(2), 5)}
        </box>
      ))}
    </box>
  );
}
