import { expect, test } from "@playwright/test";
import { signInAs, stubStaffApi } from "./staff-api-fixtures";

test("admin signs in, sees dashboard, and opens course management", async ({ page }) => {
  await stubStaffApi(page, "ADMIN");
  await signInAs(page, "admin");

  await expect(page.getByRole("heading", { name: "Bảng điều hành quản trị" })).toBeVisible();
  await page.getByRole("link", { name: "Khóa học" }).first().click();
  await expect(page.getByRole("heading", { name: "Khóa học" })).toBeVisible();
  await expect(page.getByText("SE401")).toBeVisible();
});

test("mobile admin opens the off-canvas navigation without page overflow", async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 800 });
  await stubStaffApi(page, "ADMIN");
  await signInAs(page, "admin");

  await page.getByRole("button", { name: "Mở menu điều hướng" }).click();
  await expect(page.getByRole("navigation", { name: "Điều hướng CMS trên di động" })).toBeVisible();
  expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBeTruthy();
});
