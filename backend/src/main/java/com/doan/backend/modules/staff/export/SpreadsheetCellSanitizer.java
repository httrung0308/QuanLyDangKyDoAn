package com.doan.backend.modules.staff.export;

public final class SpreadsheetCellSanitizer {

    private SpreadsheetCellSanitizer() {
    }

    public static String neutralize(String value) {
        if (value == null || value.isEmpty()) {
            return "";
        }
        int index = 0;
        while (index < value.length()) {
            char ch = value.charAt(index);
            if (!Character.isWhitespace(ch) && !Character.isISOControl(ch)) {
                break;
            }
            index++;
        }
        if (index < value.length() && isFormulaPrefix(value.charAt(index))) {
            return "'" + value;
        }
        return value;
    }

    private static boolean isFormulaPrefix(char value) {
        return value == '=' || value == '+' || value == '-' || value == '@';
    }
}
