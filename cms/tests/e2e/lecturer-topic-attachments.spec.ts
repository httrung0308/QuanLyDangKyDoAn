import { expect, test } from "@playwright/test";
import { signInAs, stubStaffApi } from "./staff-api-fixtures";

test("lecturer uploads and deletes an owned topic supporting file", async ({ page }) => {
  await stubStaffApi(page, "LECTURER");
  await signInAs(page, "lecturer");
  await page.goto("/lecturer/courses/course-1/topics");
  await page.getByRole("button", { name: "Chi tiết" }).first().click();

  await page.getByLabel("Tệp đính kèm").setInputFiles({
    name: "brief.pdf", mimeType: "application/pdf", buffer: Buffer.from("brief")
  });
  await page.getByRole("button", { name: "Tải tệp lên" }).click();
  await expect(page.getByRole("link", { name: /brief\.pdf/ })).toBeVisible();
  await page.getByRole("button", { name: "Xóa brief.pdf" }).click();
  await expect(page.getByText("Chưa có tệp đính kèm")).toBeVisible();
});
