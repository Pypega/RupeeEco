import { h } from "../jsx";
import { C, T } from "../theme";
import { Group, Button } from "../components/mcontrol";
import type { SourceGroup, Stats, TwilightStats } from "../types";

function signed(value = 0) {
  return value > 0 ? `+${value}` : String(value);
}

function CompareRow({ label, current, lifetime, header = false }: {
  label: string;
  current: string | number;
  lifetime: string | number;
  header?: boolean;
}) {
  return (
    <box style={{ flexDirection: "row", alignItems: "center", width: "100%", paddingY: 3 }}>
      <text style={{ width: "42%", color: C.buttonText, fontFamily: C.fontBody, fontSize: T.metadata, fontWeight: header ? 700 : 400 }}>{label}</text>
      <text style={{ width: "29%", color: C.accent, fontFamily: header ? C.fontBody : C.fontMono, fontSize: T.metadata, textAlign: "right" }}>{current}</text>
      <text style={{ width: "29%", color: C.gold, fontFamily: header ? C.fontBody : C.fontMono, fontSize: T.metadata, textAlign: "right" }}>{lifetime}</text>
    </box>
  );
}

function CompareHeader() {
  return <CompareRow label="Metric" current="Current save" lifetime="Lifetime" header />;
}

function ActivityRows({ stats, global }: { stats: Stats; global: Stats }) {
  const counters = [
    ["hits", "Attack hits"], ["enemyDamages", "Enemy damage events"], ["kills", "Enemy kills"],
    ["parries", "Parries"], ["blocks", "Shield blocks"], ["shieldAttacks", "Shield attacks"],
    ["itemUses", "Item uses"], ["rolls", "Front rolls"], ["rollCrashes", "Roll crashes"],
    ["swims", "Swimming starts"], ["climbs", "Climbs / wall catches"], ["horseRides", "Horse rides"],
    ["deathsByZeroRupees", "Zero-rupee death events"],
  ];
  return <box style={{ flexDirection: "column", width: "100%" }}>
    <CompareHeader />
    {counters.map(([key, label]) => <CompareRow key={key} label={label} current={stats[key] ?? 0} lifetime={global[key] ?? 0} />)}
  </box>;
}

function TwilightRows({ current = {}, lifetime = {} }: { current?: TwilightStats; lifetime?: TwilightStats }) {
  const effects: Array<{ amount: keyof TwilightStats; count: keyof TwilightStats; label: string; direction: number }> = [
    { amount: "gainSuppressed", count: "gainSuppressedCount", label: "Shadow: gains suppressed", direction: -1 },
    { amount: "lossPrevented", count: "lossPreventedCount", label: "Light: losses prevented", direction: 1 },
    { amount: "invertedToLoss", count: "invertedToLossCount", label: "Gain turned into loss", direction: -1 },
    { amount: "invertedToGain", count: "invertedToGainCount", label: "Loss turned into gain", direction: 1 },
  ];
  return (
    <box style={{ flexDirection: "column", width: "100%" }}>
      {effects.map(({ amount, count, label, direction }) => <CompareRow
        key={amount}
        label={label}
        current={`${signed((current[amount] ?? 0) * direction)} (${current[count] ?? 0}x)`}
        lifetime={`${signed((lifetime[amount] ?? 0) * direction)} (${lifetime[count] ?? 0}x)`}
      />)}
    </box>
  );
}

function TableRow({ cells, widths, header = false }: { cells: Array<string | number>; widths: number[]; header?: boolean }) {
  return (
    <box style={{ flexDirection: "column", width: "100%" }}>
      <box style={{ flexDirection: "row", width: "100%", alignItems: "center", paddingY: 4 }}>
        {cells.map((cell, index) => <text key={index} style={{
          width: `${widths[index]}%`, color: header ? C.gold : index === 0 ? C.buttonText : C.text,
          fontFamily: header || index === 0 ? C.fontBody : C.fontMono, fontSize: T.micro,
          fontWeight: header ? 700 : 400, textAlign: index === 0 ? "left" : "right",
        }}>{cell}</text>)}
      </box>
      <box style={{ height: 1, width: "100%", backgroundColor: C.border }} />
    </box>
  );
}

function twilightValue(stats: TwilightStats | undefined, amount: keyof TwilightStats, count: keyof TwilightStats, direction: number) {
  return `${signed((stats?.[amount] ?? 0) * direction)} / ${stats?.[count] ?? 0}`;
}

function SourceTables({ groups }: { groups: SourceGroup[] }) {
  return <box style={{ flexDirection: "column", width: "100%" }}>
    {groups.filter((group) => (group.details?.length ?? 0) > 0).map((group) => <Group key={group.id} title={group.label}>
      <TableRow header widths={[32, 8, 14, 14, 14, 18]} cells={["Action", "Count", "Gained", "Lost", "Twilight", "Final + / -"]} />
      {(group.details ?? []).map((detail) => <TableRow key={detail.id} widths={[32, 8, 14, 14, 14, 18]} cells={[
        detail.label, detail.actions ?? 0, signed(detail.gained), signed(-(detail.lost ?? 0)), signed(detail.reversed),
        `${signed(detail.finalGained)} / ${signed(-(detail.finalLost ?? 0))}`,
      ]} />)}
      <text style={{ color: C.gold, fontFamily: C.fontBody, fontSize: T.metadata, marginTop: 8 }}>Twilight effects: amount / triggers</text>
      <TableRow header widths={[32, 17, 17, 17, 17]} cells={["Action", "Shadow", "Light", "Gain to loss", "Loss to gain"]} />
      {(group.details ?? []).map((detail) => <TableRow key={detail.id} widths={[32, 17, 17, 17, 17]} cells={[
        detail.label,
        twilightValue(detail.twilight, "gainSuppressed", "gainSuppressedCount", -1),
        twilightValue(detail.twilight, "lossPrevented", "lossPreventedCount", 1),
        twilightValue(detail.twilight, "invertedToLoss", "invertedToLossCount", -1),
        twilightValue(detail.twilight, "invertedToGain", "invertedToGainCount", 1),
      ]} />)}
    </Group>)}
  </box>;
}

export function mv_Stats({
  stats,
  global,
  sourceBreakdown,
  emit,
}: {
  stats: Stats;
  global: Stats & { sourceBreakdown?: SourceGroup[] };
  sourceBreakdown: SourceGroup[];
  emit: (action: string, data?: Record<string, any>) => void;
}) {
  return (
    <box style={{ backgroundColor: "transparent", padding: 16, width: "100%" }}>
      <Group title="All actions: totals">
        <CompareHeader />
        <CompareRow label="Final rupees gained" current={signed(stats.rupeesGained)} lifetime={signed(global.rupeesGained)} />
        <CompareRow label="Final rupees lost" current={signed(-(stats.rupeesLost ?? 0))} lifetime={signed(-(global.rupeesLost ?? 0))} />
        <CompareRow label="Net rupees" current={signed((stats.rupeesGained ?? 0) - (stats.rupeesLost ?? 0))} lifetime={signed((global.rupeesGained ?? 0) - (global.rupeesLost ?? 0))} />
        <CompareRow label="Rupee actions" current={stats.rupeeActions ?? 0} lifetime={global.rupeeActions ?? 0} />
      </Group>
      <Group title="All actions: Twilight">
        <CompareHeader />
        <CompareRow label="Twilight adjustment" current={signed(sourceBreakdown.reduce((sum, group) => sum + (group.reversed ?? 0), 0))} lifetime={signed((global.sourceBreakdown ?? []).reduce((sum, group) => sum + (group.reversed ?? 0), 0))} />
        <TwilightRows current={stats.twilight} lifetime={global.twilight} />
      </Group>
      <Group title="Current save: actions">
        <SourceTables groups={sourceBreakdown} />
      </Group>
      <Group title="Lifetime: actions">
        <SourceTables groups={global.sourceBreakdown ?? []} />
      </Group>
      <Group title="Activity">
        <ActivityRows stats={stats} global={global} />
      </Group>
      <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 8, paddingTop: 4 }}>
        <Button
          label="Reset current save stats"
          frameWidth={250}
          color={C.warning}
          textColor={C.buttonText}
          onClick={() => emit("resetStats")}
        />
        <Button
          label="Reset global stats"
          frameWidth={200}
          color={C.warning}
          textColor={C.buttonText}
          onClick={() => emit("resetGlobalStats")}
        />
      </box>
    </box>
  );
}
