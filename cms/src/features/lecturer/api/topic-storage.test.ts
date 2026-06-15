import { beforeEach, describe, expect, it, vi } from "vitest";
import { getDownloadURL, uploadBytes } from "firebase/storage";
import { uploadTopicSupportingFile } from "./topic-storage";

vi.mock("firebase/storage", () => ({
  getStorage: vi.fn(() => ({})),
  ref: vi.fn((_storage, path: string) => ({ fullPath: path })),
  uploadBytes: vi.fn(),
  getDownloadURL: vi.fn(),
  deleteObject: vi.fn()
}));
vi.mock("../../../lib/firebase/firebase-app", () => ({ firebaseApp: {} }));

describe("uploadTopicSupportingFile", () => {
  beforeEach(() => vi.clearAllMocks());

  it("uploads an allowed file into the topic attachment storage path", async () => {
    vi.mocked(getDownloadURL).mockResolvedValue("https://download.test/brief");
    const file = new File(["brief"], "Brief PDF.pdf", { type: "application/pdf" });

    const payload = await uploadTopicSupportingFile("topic-1", file);

    expect(uploadBytes).toHaveBeenCalledWith(expect.objectContaining({
      fullPath: expect.stringMatching(/^topics\/topic-1\/attachments\/.+-Brief-PDF\.pdf$/)
    }), file);
    expect(payload).toEqual(expect.objectContaining({
      fileName: "Brief PDF.pdf",
      fileType: "pdf",
      sizeBytes: file.size,
      downloadUrl: "https://download.test/brief"
    }));
  });

  it("rejects unsupported or oversized files before upload", async () => {
    const file = new File(["script"], "script.exe", { type: "application/octet-stream" });
    await expect(uploadTopicSupportingFile("topic-1", file)).rejects.toThrow("Unsupported file type");
    expect(uploadBytes).not.toHaveBeenCalled();
  });
});
