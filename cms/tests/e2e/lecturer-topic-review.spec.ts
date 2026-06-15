import { expect, test } from "@playwright/test";
import { signInAs, stubStaffApi } from "./staff-api-fixtures";

test("lecturer approves a pending custom topic", async ({ page }) => {
  await stubStaffApi(page, "LECTURER");
  await signInAs(page, "lecturer");
  await page.goto("/lecturer/courses/course-1/topics?reviewTopic=topic-pending");

  await expect(page.getByRole("heading", { name: "Xét duyệt đề tài tự đề xuất" })).toBeVisible();
  await expect(page.getByText("Student energy insight").first()).toBeVisible();
  await page.getByRole("button", { name: "Duyệt" }).click();
  await expect(page.getByText("Không có đề tài tự đề xuất đang chờ duyệt")).toBeVisible();
});
