declare module "Courage.ModUi" {
  export type ModUiPanelProps = {
    state: Record<string, any>;
    emit: (action: string, data?: Record<string, any>) => void;
  };
}

declare namespace JSX {
  interface IntrinsicAttributes {
    key?: string | number;
  }
  interface ElementChildrenAttribute {
    children: {};
  }
  interface IntrinsicElements {
    box: Record<string, any>;
    text: Record<string, any>;
    image: Record<string, any>;
    textinput: Record<string, any>;
  }
}

declare var __cr_mod_register: (
  modId: string,
  definition: { Panel: (props: any) => any; title: string },
) => void;

declare var __CR_MOD_UI__: {
  layout: { width: number; height: number; scale: number };
  components: {
    FrameButton: (props: {
      width: number;
      height: number;
      font: number;
      label: string;
      selected: boolean;
      danger?: boolean;
      disabled?: boolean;
      pressed?: boolean;
      onHover?: () => void;
      onPress: () => void;
    }) => ReturnType<typeof import("./jsx").h>;
  };
};
declare var __CREACT_REACT__: {
  useState: <T>(initial: T | (() => T)) => [T, (value: T | ((current: T) => T)) => void];
  useEffect: (effect: () => void | (() => void), dependencies?: any[]) => void;
  useRef: <T>(initial: T) => { current: T };
};
declare var __cr_native: { dispatch: (message: string) => void; setFocus: (handle: number) => void } | undefined;
