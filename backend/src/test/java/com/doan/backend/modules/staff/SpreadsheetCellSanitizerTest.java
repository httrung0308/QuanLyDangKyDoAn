package com.doan.backend.modules.staff;

import com.doan.backend.modules.staff.export.SpreadsheetCellSanitizer;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class SpreadsheetCellSanitizerTest {

    @Test
    void neutralize_prefixesFormulaLikeValuesWithApostrophe() {
        assertThat(SpreadsheetCellSanitizer.neutralize("=cmd")).isEqualTo("'=cmd");
        assertThat(SpreadsheetCellSanitizer.neutralize("+SUM(A1:A2)")).isEqualTo("'+SUM(A1:A2)");
        assertThat(SpreadsheetCellSanitizer.neutralize("-10")).isEqualTo("'-10");
        assertThat(SpreadsheetCellSanitizer.neutralize("@user")).isEqualTo("'@user");
        assertThat(SpreadsheetCellSanitizer.neutralize(" \t=cmd")).isEqualTo("' \t=cmd");
        assertThat(SpreadsheetCellSanitizer.neutralize("\n+cmd")).isEqualTo("'\n+cmd");
    }

    @Test
    void neutralize_keepsPlainAndBlankValues() {
        assertThat(SpreadsheetCellSanitizer.neutralize("Team Alpha")).isEqualTo("Team Alpha");
        assertThat(SpreadsheetCellSanitizer.neutralize("")).isEqualTo("");
        assertThat(SpreadsheetCellSanitizer.neutralize(null)).isEqualTo("");
    }
}
