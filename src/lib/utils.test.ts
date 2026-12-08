import { describe, expect, it } from "vitest"

import { cn } from "@/lib/utils"

describe("cn", () => {
  it("menggabungkan class", () => {
    expect(cn("px-2", "py-1")).toBe("px-2 py-1")
  })

  it("menyelesaikan konflik class Tailwind", () => {
    expect(cn("px-2", "px-4")).toBe("px-4")
  })
})
