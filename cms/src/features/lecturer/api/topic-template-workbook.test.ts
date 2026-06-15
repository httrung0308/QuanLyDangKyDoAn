import { describe, expect, it } from "vitest";
import { buildTopicTemplateWorkbook } from "./topic-template-workbook";

describe("buildTopicTemplateWorkbook", () => {
  it("creates a real xlsx zip blob that can be downloaded and uploaded", async () => {
    const blob = buildTopicTemplateWorkbook();

    expect(blob.type).toBe("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
    expect(blob.size).toBeGreaterThan(1000);
  });
});
