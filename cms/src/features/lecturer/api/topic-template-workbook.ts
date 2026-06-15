const templateRows = [
  ["Tên đề tài", "Mô tả", "Công nghệ", "Độ khó", "Số nhóm tối đa"],
  [
    "Ứng dụng quản lý đồ án",
    "Mô tả mục tiêu, phạm vi và sản phẩm cần nộp",
    "React, Spring Boot, PostgreSQL",
    "medium",
    "3"
  ]
];

const encoder = new TextEncoder();

export function buildTopicTemplateWorkbook() {
  const worksheet = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <sheetData>
    ${templateRows.map((row, rowIndex) => `<row r="${rowIndex + 1}">
      ${row.map((value, columnIndex) => cellXml(rowIndex + 1, columnIndex, value)).join("")}
    </row>`).join("")}
  </sheetData>
</worksheet>`;

  return zipFiles({
    "[Content_Types].xml": `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>`,
    "_rels/.rels": `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>`,
    "xl/workbook.xml": `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets><sheet name="topics" sheetId="1" r:id="rId1"/></sheets>
</workbook>`,
    "xl/_rels/workbook.xml.rels": `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
</Relationships>`,
    "xl/worksheets/sheet1.xml": worksheet
  });
}

function cellXml(rowNumber: number, columnIndex: number, value: string) {
  const cellRef = `${String.fromCharCode(65 + columnIndex)}${rowNumber}`;
  if (rowNumber > 1 && columnIndex === 4) {
    return `<c r="${cellRef}"><v>${Number(value)}</v></c>`;
  }
  return `<c r="${cellRef}" t="inlineStr"><is><t>${escapeXml(value)}</t></is></c>`;
}

function escapeXml(value: string) {
  return value
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&apos;");
}

function zipFiles(files: Record<string, string>) {
  const localParts: Uint8Array[] = [];
  const centralParts: Uint8Array[] = [];
  let offset = 0;

  Object.entries(files).forEach(([name, content]) => {
    const nameBytes = encoder.encode(name);
    const data = encoder.encode(content);
    const crc = crc32(data);
    const localHeader = header(30, 0x04034b50);
    writeCommonHeader(localHeader, crc, data.length, nameBytes.length);
    localParts.push(localHeader, nameBytes, data);

    const centralHeader = header(46, 0x02014b50);
    view(centralHeader).setUint16(4, 20, true);
    writeCommonHeader(centralHeader, crc, data.length, nameBytes.length);
    view(centralHeader).setUint32(42, offset, true);
    centralParts.push(centralHeader, nameBytes);
    offset += localHeader.length + nameBytes.length + data.length;
  });

  const centralSize = centralParts.reduce((sum, part) => sum + part.length, 0);
  const end = header(22, 0x06054b50);
  const endView = view(end);
  endView.setUint16(8, Object.keys(files).length, true);
  endView.setUint16(10, Object.keys(files).length, true);
  endView.setUint32(12, centralSize, true);
  endView.setUint32(16, offset, true);

  return new Blob([concatBytes([...localParts, ...centralParts, end])], {
    type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
  });
}

function concatBytes(parts: Uint8Array[]) {
  const output = new Uint8Array(parts.reduce((sum, part) => sum + part.length, 0));
  let offset = 0;
  parts.forEach((part) => {
    output.set(part, offset);
    offset += part.length;
  });
  return output;
}

function header(size: number, signature: number) {
  const bytes = new Uint8Array(size);
  view(bytes).setUint32(0, signature, true);
  return bytes;
}

function writeCommonHeader(bytes: Uint8Array, crc: number, dataLength: number, nameLength: number) {
  const dataView = view(bytes);
  dataView.setUint16(bytes.length === 30 ? 4 : 6, 20, true);
  dataView.setUint32(bytes.length === 30 ? 14 : 16, crc, true);
  dataView.setUint32(bytes.length === 30 ? 18 : 20, dataLength, true);
  dataView.setUint32(bytes.length === 30 ? 22 : 24, dataLength, true);
  dataView.setUint16(bytes.length === 30 ? 26 : 28, nameLength, true);
}

function view(bytes: Uint8Array) {
  return new DataView(bytes.buffer);
}

function crc32(data: Uint8Array) {
  let crc = 0xffffffff;
  for (const byte of data) {
    crc ^= byte;
    for (let i = 0; i < 8; i++) {
      crc = (crc >>> 1) ^ (0xedb88320 & -(crc & 1));
    }
  }
  return (crc ^ 0xffffffff) >>> 0;
}
