import type { ThemeConfig } from "antd";

export const antTheme: ThemeConfig = {
  token: {
    colorPrimary: "#465FFF",
    colorSuccess: "#12B76A",
    colorWarning: "#F79009",
    colorError: "#F04438",
    colorInfo: "#465FFF",
    colorBgBase: "#F9FAFB",
    colorBgContainer: "#FFFFFF",
    colorBgElevated: "#FFFFFF",
    colorBorder: "#E4E7EC",
    colorSplit: "#EAECF0",
    colorText: "#101828",
    colorTextSecondary: "#667085",
    borderRadius: 12,
    controlHeight: 44,
    controlHeightLG: 48,
    fontFamily: "'Outfit', Arial, sans-serif",
    boxShadowSecondary: "0 12px 24px rgba(16, 24, 40, 0.08)"
  },
  components: {
    Button: {
      primaryShadow: "0 1px 2px rgba(16, 24, 40, 0.05)",
      fontWeight: 500
    },
    Card: {
      paddingLG: 20,
      headerFontSize: 16
    },
    Layout: {
      bodyBg: "#F9FAFB",
      headerBg: "#FFFFFF",
      siderBg: "#FFFFFF"
    },
    Table: {
      headerBg: "#F9FAFB",
      rowHoverBg: "#F2F7FF",
      borderColor: "#EAECF0"
    },
    Tabs: {
      itemSelectedColor: "#465FFF",
      inkBarColor: "#465FFF"
    }
  }
};
