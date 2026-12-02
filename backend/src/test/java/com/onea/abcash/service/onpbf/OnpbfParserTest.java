package com.onea.abcash.service.onpbf;

import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class OnpbfParserTest {

    private final OnpbfParser parser = new OnpbfParser();

    @Test
    void litLeGroupeEnCoursEtIgnoreLentete() {
        String html = """
                <h5><span class="sp-main">Ouagadougou</span></h5>
                <table><tbody>
                <tr><td>21/11/2026 au 28/11/2026</td><td>3</td><td>OUAGADOUGOU</td>
                <td><a href="https://ordrepharmacien.bf/index.php/groupe-3-ouagadougou/">Groupe 3</a></td></tr>
                </tbody></table>
                <h5><span class="sp-main">Région ordinale de l&#8217;Est</span></h5>
                <table><tbody>
                <tr><td>22/11/2025 au 29/11/2025</td><td>FADA</td><td>ZELI, GRACE LAAFIA</td></tr>
                </tbody></table>
                """;

        List<OnpbfParser.PeriodeGarde> periodes = parser.lireProgramme(html);

        assertEquals(2, periodes.size());
        OnpbfParser.PeriodeGarde ouaga = periodes.get(0);
        assertEquals(LocalDate.of(2026, 11, 21), ouaga.debut());
        assertEquals(LocalDate.of(2026, 11, 28), ouaga.fin());
        assertEquals("Ouagadougou", ouaga.ville());
        assertEquals("3", ouaga.groupe());
        assertTrue(ouaga.pageGroupe().contains("groupe-3-ouagadougou"));
        assertEquals(List.of("ZELI", "GRACE LAAFIA"), periodes.get(1).noms());
        assertEquals("Fada", periodes.get(1).ville());
    }

    @Test
    void litLesPharmaciesDuGroupe() {
        String html = """
                <table>
                <tr><th>N°</th><th>PHARMACIE</th><th>TELEPHONE</th><th>SITUATION GEOGRAPHIQUE</th></tr>
                <tr><td>1</td><td>Aïmèvo </td><td>25 39 36 99</td><td>Face de la mairie</td></tr>
                </table>
                """;

        List<OnpbfParser.PharmaciePubliee> pharmacies = parser.lireGroupe(html);

        assertEquals(1, pharmacies.size());
        assertEquals("Aïmèvo", pharmacies.get(0).nom());
        assertEquals("25 39 36 99", pharmacies.get(0).telephone());
        assertEquals("aimevo", OnpbfSyncService.cle("Ouagadougou", "Pharmacie Aïmèvo").split("\\|")[1]);
    }
}
