package com.doan.backend.modules.staff.dto.response;

public record ExportFileResponse(String filename, String contentType, byte[] content) {
}
