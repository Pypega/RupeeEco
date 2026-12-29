import { h } from "../jsx";
import { C, compactLayout } from "../theme";
import { Group, Row, Button } from "../components/mcontrol";
import { SoundBox } from "../components/uiSound";
import { RupeePixelGlyph, BagSilhouette, DifficultyButton } from "../components/mvisual_Rupee";
import { DIFFICULTY_ORDER, DIFFICULTY_TINTS, difficultyLabel } from "../shared/settingsDifficulty";

type DifficultyProps = {
  difficulty: string;
  difficultyIcons: Record<string, string>;
  difficultyData?: Record<string, any>;
  settings: Record<string, any>;
  emit: (action: string, data?: Record<string, any>) => void;
};

type Metric = { label: string; key: string; format?: "chance" | "odds" | "rupees" | "ms" | "scale" | "factor" | "boolean" };

const metricGroups: { title: string; metrics: Metric[] }[] = [
  { title: "Damage and combat", metrics: [
    { label: "Loss per damage unit", key: "damageRupeeLossPerDamage", format: "rupees" },
    { label: "Death at zero rupees", key: "deathAtZeroRupees", format: "boolean" },
    { label: "Hit reward per roll", key: "hitRewardAmount", format: "rupees" },
    { label: "Hit status 0 chance", key: "hitStatus0Chance", format: "chance" },
    { label: "Hit status 1 chance", key: "hitStatus1Chance", format: "chance" },
    { label: "Hit status 2 chance", key: "hitStatus2Chance", format: "chance" },
    { label: "Hit status 2 rolls", key: "hitStatus2Rolls" },
    { label: "Enemy kill chance", key: "enemyKillRewardChance", format: "chance" },
    { label: "Enemy kill reward", key: "enemyKillRewardAmount", format: "rupees" },
    { label: "Parry window", key: "parryWindowMs", format: "ms" },
    { label: "Parry reward chance", key: "parryRewardChance", format: "chance" },
    { label: "Parry reward", key: "parryRewardAmount", format: "rupees" },
    { label: "Shield block chance", key: "shieldBlockRewardChance", format: "chance" },
    { label: "Shield block reward", key: "shieldBlockRewardAmount", format: "rupees" },
  ] },
  { title: "Item use", metrics: [
    { label: "Combat item cost chance", key: "itemUseCostChance", format: "chance" },
    { label: "Item base cost", key: "itemUseCostAmount", format: "rupees" },
    { label: "Non-combat costs", key: "nonCombatCosts", format: "boolean" },
    { label: "New events active", key: "newEventsLive", format: "boolean" },
  ] },
  { title: "Roll and movement", metrics: [
    { label: "Roll event odds", key: "rollEventOdds", format: "odds" },
    { label: "Roll gain", key: "rollGainAmount", format: "rupees" },
    { label: "Roll loss", key: "rollLoseAmount", format: "rupees" },
    { label: "Roll crash loss chance", key: "rollCrashLossChance", format: "chance" },
    { label: "Roll crash loss", key: "rollCrashLossAmount", format: "rupees" },
    { label: "Movement event odds", key: "movementEventOdds", format: "odds" },
    { label: "Movement gain", key: "movementGainAmount", format: "rupees" },
    { label: "Movement loss", key: "movementLoseAmount", format: "rupees" },
  ] },
  { title: "Progression scaling", metrics: [
    { label: "Heart baseline", key: "heartScalingBaselineContainers" },
    { label: "Gain / extra heart", key: "heartGainScalingPerContainer", format: "scale" },
    { label: "Loss / extra heart", key: "heartLossScalingPerContainer", format: "scale" },
    { label: "Gain / dungeon clear", key: "progressionDungeonGainPerClear", format: "scale" },
    { label: "Loss / dungeon clear", key: "progressionDungeonLossPerClear", format: "scale" },
    { label: "Gain / key item", key: "progressionKeyItemGainPerItem", format: "scale" },
    { label: "Loss / key item", key: "progressionKeyItemLossPerItem", format: "scale" },
    { label: "Enemy base factor", key: "enemyScalingMultiplier", format: "factor" },
    { label: "Player base factor", key: "playerScalingMultiplier", format: "factor" },
  ] },
  { title: "Critical hearts", metrics: [
    { label: "Minimum missing hearts", key: "criticalMissingHearts" },
    { label: "Maximum remaining hearts", key: "criticalRemaining" },
    { label: "Loss coefficient", key: "criticalDamageMultiplier", format: "factor" },
    { label: "Gain coefficient", key: "criticalRewardMultiplier", format: "factor" },
  ] },
  { title: "Twilight effects", metrics: [
    { label: "Shadow chance", key: "twilightShadowLeakChance", format: "chance" },
    { label: "Shadow gain reduction", key: "twilightShadowLeakAmount", format: "rupees" },
    { label: "Light chance", key: "twilightLightSuppressionChance", format: "chance" },
    { label: "Light loss reduction", key: "twilightLightSuppressionAmount", format: "rupees" },
    { label: "Random inversion chance", key: "twilightInversionChance", format: "chance" },
    { label: "Random inversion amount", key: "twilightInversionAmount", format: "rupees" },
  ] },
];

function metricValue(metric: Metric, data: Record<string, any>, tier: string): string {
  const value = metric.key === "criticalRemaining" ? data.criticalHeartThresholds?.[tier] ?? 2
    : metric.key === "nonCombatCosts" ? !["green", "blue"].includes(tier) && Boolean(data.newEventsLive)
    : data[metric.key];
  if (value === undefined || value === null) return "-";
  if (metric.format === "boolean") return value ? "On" : "Off";
  if (typeof value !== "number") return String(value);
  if (metric.format === "chance") return `${value}%`;
  if (metric.format === "odds") return `1/${value}`;
  if (metric.format === "rupees") return `${value} R`;
  if (metric.format === "ms") return `${value} ms`;
  if (metric.format === "scale") return `${Number((value * 100).toFixed(2))}%`;
  if (metric.format === "factor") return `${value}x`;
  return String(value);
}

const COMPACT_GLYPH_SCALE = 0.82;
const COMPACT_BAG_TOP = -13;

function CompactDifficultyButton({ name, active, onClick }: { name: string; active: boolean; onClick: () => void }) {
  return (
    <SoundBox role="button" onClick={onClick} style={{ width: 38, height: 50, position: "relative", alignItems: "center", justifyContent: "center" }}>
      <box style={{ position: "absolute", width: 45, height: 45, alignItems: "center", justifyContent: "center" }}>
        <box style={{ position: "absolute", top: COMPACT_BAG_TOP, left: 0, right: 0, height: 45 }}>
          {active && <BagSilhouette />}
        </box>
        <box style={{ position: "relative", zIndex: 1, transform: `matrix(${COMPACT_GLYPH_SCALE}, 0, 0, ${COMPACT_GLYPH_SCALE}, 0, 0)` }}>
          <RupeePixelGlyph tint={DIFFICULTY_TINTS[name] ?? "#d6b46a"} selected={active} />
        </box>
      </box>
    </SoundBox>
  );
}

function CompareRow({ label, a, b }: { label: string; a: any; b: any }) {
  return (
    <box style={{ flexDirection: "row", alignItems: "center", paddingY: 3 }}>
      <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: 14, flexGrow: 1 }}>{label}</text>
      <box style={{ flexDirection: "row", alignItems: "center", width: 160, flexShrink: 0 }}>
        <text style={{ color: C.accent, fontFamily: C.fontMono, fontSize: 14, width: 72, textAlign: "right" }}>{String(a)}</text>
        <text style={{ color: C.dim, fontFamily: C.fontMono, fontSize: 14, width: 16, textAlign: "center" }}>|</text>
        <text style={{ color: C.gold, fontFamily: C.fontMono, fontSize: 14, width: 72, textAlign: "left" }}>{String(b)}</text>
      </box>
    </box>
  );
}

function MetricColumns({ children }: { children: any[] }) {
  const midpoint = Math.ceil(children.length / 2);
  return (
    <box style={{ flexDirection: compactLayout() ? "column" : "row", gap: 16, width: "100%", maxWidth: 1000 }}>
      <box style={{ flexGrow: 1, flexBasis: 0 }}>{children.slice(0, midpoint)}</box>
      <box style={{ flexGrow: 1, flexBasis: 0 }}>{children.slice(midpoint)}</box>
    </box>
  );
}

export function mv_Settings_Difficulty({ difficulty, difficultyIcons, difficultyData, settings, emit }: DifficultyProps) {
  const React = globalThis.__CREACT_REACT__;
  const [compareMode, setCompareMode] = React.useState(false);
  const [compareLeft, setCompareLeft] = React.useState(difficulty);
  const [compareRight, setCompareRight] = React.useState(
    () => (difficultyData ? DIFFICULTY_ORDER.find((key) => key !== difficulty && difficultyData[key]) ?? difficulty : difficulty),
  );
  const tierKeys = DIFFICULTY_ORDER.filter((key) => Boolean(difficultyData?.[key]));
  const compareLeftData = difficultyData?.[compareLeft] ?? {};
  const compareRightData = difficultyData?.[compareRight] ?? {};
  const selectDifficulty = (name: string) => emit("setDifficulty", { value: name });
  const difficultyButton = (name: string) => (
    <DifficultyButton
      label={difficultyLabel(name)}
      tint={DIFFICULTY_TINTS[name]}
      active={difficulty === name}
      icon={difficultyIcons[name]}
      onClick={() => selectDifficulty(name)}
    />
  );

  return (
    <box style={{ flexDirection: "column" }}>
      <Group title="Selection">
        <box style={{ flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: 10 }}>
          {!compareMode && (
            <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 6, alignItems: "center" }}>
              {tierKeys.map((key) => difficultyButton(key))}
            </box>
          )}
          <box style={{ flexDirection: "column", justifyContent: "center" }}>
            <Button
              label={`Compare: ${compareMode ? "ON" : "OFF"}`}
              active={compareMode}
              compact
              onClick={() => {
                if (!compareMode) {
                  setCompareLeft(difficulty);
                  setCompareRight(tierKeys.find((key) => key !== difficulty) ?? difficulty);
                }
                setCompareMode((value: boolean) => !value);
              }}
            />
          </box>
        </box>
      </Group>
      {compareMode && (
        <Group title="Compare difficulty presets">
          <box style={{ flexDirection: "row", alignItems: "center", gap: 8, marginBottom: 4 }}>
            <box style={{ flexDirection: "column", gap: 4, flexGrow: 1, minWidth: 0 }}>
              <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: 14 }}>Left</text>
              <box style={{ flexDirection: "row", gap: 1, alignItems: "center", flexWrap: "wrap" }}>
                {tierKeys.map((key) => (
                  <CompactDifficultyButton key={key} name={key} active={compareLeft === key} onClick={() => setCompareLeft(key)} />
                ))}
              </box>
            </box>
            <box style={{ flexDirection: "column", gap: 4, flexGrow: 1, minWidth: 0 }}>
              <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: 14 }}>Right</text>
              <box style={{ flexDirection: "row", gap: 1, alignItems: "center", flexWrap: "wrap" }}>
                {tierKeys.map((key) => (
                  <CompactDifficultyButton key={key} name={key} active={compareRight === key} onClick={() => setCompareRight(key)} />
                ))}
              </box>
            </box>
          </box>
          <box style={{ flexDirection: "row", alignItems: "center", paddingY: 4 }}>
            <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: 14, flexGrow: 1 }}>Metric</text>
            <box style={{ flexDirection: "row", alignItems: "center", width: 160 }}>
              <text style={{ color: C.accent, fontSize: 14, width: 72, textAlign: "right" }}>{difficultyLabel(compareLeft)}</text>
              <box style={{ width: 16 }} />
              <text style={{ color: C.gold, fontSize: 14, width: 72 }}>{difficultyLabel(compareRight)}</text>
            </box>
          </box>
        </Group>
      )}
      {metricGroups.map((group) => (
        <Group key={group.title} title={group.title}>
          <MetricColumns>
            {group.metrics.map((metric) => compareMode
              ? <CompareRow key={metric.key} label={metric.label} a={metricValue(metric, compareLeftData, compareLeft)} b={metricValue(metric, compareRightData, compareRight)} />
              : <Row key={metric.key} label={metric.label} value={metricValue(metric, settings, difficulty)} />)}
          </MetricColumns>
        </Group>
      ))}
    </box>
  );
}
