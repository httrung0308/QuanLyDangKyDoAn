import { expect, test } from "@playwright/test";
import { signInAs, stubStaffApi } from "./staff-api-fixtures";

test("lecturer audits groups and downloads an XLSX report without document review controls", async ({ page }) => {
  await stubStaffApi(page, "LECTURER");
  await signInAs(page, "lecturer");
  await page.goto("/lecturer/courses/course-1/groups");

  await expect(page.getByRole("heading", { name: "Theo dõi nhóm" })).toBeVisible();
  await expect(page.getByRole("link", { name: "Duyệt đề xuất" })).toBeVisible();
  await expect(page.getByText(/xét duyệt tài liệu/i)).toHaveCount(0);
  await page.goto("/lecturer");
  const download = page.waitForEvent("download");
  await page.getByRole("button", { name: "Xuất Nhóm" }).click();
  await expect(await download).toBeTruthy();
});
