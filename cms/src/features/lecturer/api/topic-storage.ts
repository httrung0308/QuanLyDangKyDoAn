import { deleteObject, getDownloadURL, getStorage, ref, uploadBytes } from "firebase/storage";
import { firebaseApp } from "../../../lib/firebase/firebase-app";
import type { AttachmentPayload } from "./topic-api";

const allowedFileTypes = new Set(["pdf", "docx", "pptx", "jpg", "jpeg", "png", "zip"]);
const maxFileSizeBytes = 10 * 1024 * 1024;

export async function uploadTopicSupportingFile(topicId: string, file: File): Promise<AttachmentPayload> {
  const fileType = file.name.split(".").pop()?.toLowerCase() ?? "";
  if (!allowedFileTypes.has(fileType)) throw new Error("Unsupported file type");
  if (!file.size || file.size > maxFileSizeBytes) throw new Error("File size is invalid");
  const safeName = file.name.replace(/[^a-zA-Z0-9._-]+/g, "-");
  const storagePath = `topics/${topicId}/attachments/${crypto.randomUUID()}-${safeName}`;
  if (import.meta.env.MODE === "e2e") {
    return {
      fileName: file.name,
      downloadUrl: `https://storage.e2e.local/${storagePath}`,
      storagePath,
      fileType,
      sizeBytes: file.size
    };
  }
  const objectRef = ref(getStorage(firebaseApp), storagePath);
  await uploadBytes(objectRef, file);
  return {
    fileName: file.name,
    downloadUrl: await getDownloadURL(objectRef),
    storagePath,
    fileType,
    sizeBytes: file.size
  };
}

export function deleteTopicSupportingFile(storagePath: string) {
  if (import.meta.env.MODE === "e2e") return Promise.resolve();
  return deleteObject(ref(getStorage(firebaseApp), storagePath));
}
