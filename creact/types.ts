export type TwilightStats = {
  gainSuppressed?: number;
  gainSuppressedCount?: number;
  lossPrevented?: number;
  lossPreventedCount?: number;
  invertedToGain?: number;
  invertedToGainCount?: number;
  invertedToLoss?: number;
  invertedToLossCount?: number;
};
export type SourceDetail = { id: string; label: string; gained?: number; lost?: number; finalGained?: number; finalLost?: number; reversed?: number; actions?: number; twilight?: TwilightStats };
export type SourceGroup = {
  id: string;
  label: string;
  gained?: number;
  lost?: number;
  reversed?: number;
  details?: SourceDetail[];
};
export type Stats = { rupeesGained?: number; rupeesLost?: number; rupeeActions?: number; twilight?: TwilightStats; hasLegacyTotals?: boolean; [key: string]: any };
export type Settings = Record<string, boolean | number | string>;
export type Danger = {
  critical?: boolean;
  remaining?: number;
  max?: number;
  missing?: number;
  lossMultiplier?: number;
  rewardMultiplier?: number;
};
export type Save = { active?: boolean; fileNo?: number; fileName?: string };
export type Scaling = {
  mode?: string;
  containers?: number;
  finalGain?: number;
  finalLoss?: number;
};
export type Category = {
  category: string;
  units: number | string;
  gainByUnit: number;
  totalGain: number;
  lossByUnit: number;
  totalLoss: number;
};
export type Quest = {
  id: string;
  completed?: boolean;
  name: string;
  hint: string;
  description: string;
  reward: string;
};
export type CharacterSegment = {
  id: string;
  title: string;
  details?: string;
  completed?: boolean;
};
export type Character = {
  id: string;
  name: string;
  description?: string;
  relevance?: string;
  image?: string;
  known?: boolean;
  segments: CharacterSegment[];
};
export type StoryEntry = {
  id: string;
  chapter: number | string;
  entry: number | string;
  title: string;
  canon: boolean;
  importance: "main" | "side";
  sections?: StorySection[];
  completed?: boolean;
};
export type StorySection = { details?: string; completed?: boolean };
export type StoryChapter = { chapter: number | string; name?: string; entries: StoryEntry[] };
export type DiscoveryProbe = {
  known?: boolean;
  value?: any;
  kind?: string;
  key?: any;
  reason?: string;
};
export type TimelineEntry = {
  label?: string;
  timestamp?: string;
  eventBits?: { known?: boolean; bytes?: string; size?: number };
  changes?: Array<{ offset: number; mask: number; before: number; after: number }>;
};
export type Discovery = {
  probes?: Record<string, DiscoveryProbe>;
  before?: Record<string, DiscoveryProbe>;
  after?: Record<string, DiscoveryProbe>;
  eventBits?: {
    size?: number;
    before?: DiscoveryProbe;
    after?: DiscoveryProbe;
    changes?: Array<{
      offset: number;
      before: number;
      after: number;
      mask: number;
      bits?: Array<{
        bit: number;
        bitIndex: number;
        packed: number;
        eventFlag?: number;
        rawBeforeSet?: boolean;
        rawAfterSet?: boolean;
        nativeBitIndex?: boolean;
        nativePacked?: boolean;
        metadata?: { name?: string; description?: string };
      }>;
    }>;
  };
  timeline?: TimelineEntry[];
  items?: Array<{
    item: number;
    itemHex?: string;
    itemNativeName?: string;
    baselineObservationId?: number;
    name: string;
    source: "chest" | "pickup" | "presented" | "dialogue";
    timestamp: string;
    location?: { stage?: string; room?: number; x?: number; y?: number; z?: number };
    details?: {
      checkId?: string;
      chestFlag?: number;
      actorType?: string;
      actorParams?: number;
      actorSetId?: number;
      runtimeId?: number;
      switchNo?: number;
      shapeType?: number;
      eventNo?: number;
      chestItemPath?: number;
      configuredItem?: number;
      configuredName?: string;
      configuredItemHex?: string;
      configuredItemNativeName?: string;
      presentationItem?: number;
      presentationName?: string;
      presentationItemHex?: string;
      presentationItemNativeName?: string;
      presentationFlags?: number;
      itemBitNo?: number;
      shopCursor?: number;
      requestedRoom?: number;
      origin?: { x: number; y: number; z: number };
      flow?: number;
      node?: number;
      message?: number;
      messageNo?: number;
      currentMessageNo?: number;
      flowEventId?: number;
      eventAtSource?: { running?: boolean; mode?: number; status?: number; eventId?: number; talkXY?: boolean; preItemNo?: number; getItemNo?: number };
      eventAtGrant?: { running?: boolean; mode?: number; status?: number; eventId?: number; talkXY?: boolean; preItemNo?: number; getItemNo?: number };
      eventPartners?: Array<{ profile: number; name?: string; actorKey?: number; runtimeId?: number; actorParams?: number; group?: number; roles?: string[]; x?: number; y?: number; z?: number }>;
    };
    vanilla?: { configuredItem: number; configuredName: string; grantedItem: number; grantedName: string };
    vanillaCandidates?: Array<{ grantedItem: number; grantedName: string; matchQuality: string }>;
  }>;
  itemMessage?: string;
  itemBaselineMessage?: string;
  itemExportMessage?: string;
  itemCoordinates?: boolean;
  itemAutoExport?: boolean;
  itemStatus?: {
    sessionId?: string;
    vanillaCapture?: boolean;
    vanillaMessage?: string;
    capabilities?: { chest?: boolean; pickup?: boolean; presented?: boolean; dialogue?: boolean };
    hooks?: Array<{ name: string; available: boolean }>;
  };
};
export type Emit = (action: string, data?: Record<string, any>) => void;
