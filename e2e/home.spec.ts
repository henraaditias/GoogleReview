import { expect, test } from "@playwright/test"

test("halaman utama merespons", async ({ page }) => {
  const response = await page.goto("/")
  expect(response?.status()).toBe(200)
})
