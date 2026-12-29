export const DIFFICULTY_ORDER = ["green", "blue", "yellow", "red", "purple", "orange", "silver"] as const;

export const DIFFICULTY_TINTS: Record<string, string> = {
  green: "#55c85a",
  blue: "#6f9cff",
  yellow: "#f4df50",
  red: "#ef6666",
  purple: "#bc73f3",
  orange: "#f2a04e",
  silver: "#d8dde5",
};

export const difficultyLabel = (value: string) =>
  value ? value[0].toUpperCase() + value.slice(1) : value;
