package tn.esprit.backend;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import tn.esprit.backend.controller.*;
import tn.esprit.backend.controller.ApiRequests.*;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
class ControllerCrudTests {
    @Autowired EntrepriseController entreprises;
    @Autowired EquipeController equipes;
    @Autowired ProjetController projets;
    @Autowired ProjetDetailleController details;

    @Test void entrepriseCreateUpdateAndRejectUnknownId() {
        var e = entreprises.addEntreprise(new EntrepriseRequest(999999L, "TechNova", "Tunis"));
        assertNotEquals(999999L, e.getId());
        assertEquals("Ariana", entreprises.updateEntreprise(new EntrepriseRequest(e.getId(), "TechNova", "Ariana")).getAdresse());
        assertEquals(HttpStatus.NOT_FOUND, assertThrows(ResponseStatusException.class,
            () -> entreprises.updateEntreprise(new EntrepriseRequest(-1L, "Invalide", "Tunis"))).getStatusCode());
        assertEquals(HttpStatus.BAD_REQUEST, assertThrows(ResponseStatusException.class,
            () -> entreprises.updateEntreprise(new EntrepriseRequest(null, "Invalide", "Tunis"))).getStatusCode());
    }

    @Test void equipeUpdatePreservesEntrepriseAssociation() {
        var e = entreprises.addEntreprise(new EntrepriseRequest(null, "Cloud", "Tunis"));
        var t = equipes.addEquipe(new EquipeRequest(900000L, "DevOps", "CI/CD"));
        assertNotEquals(900000L, t.getId());
        equipes.assignEquipeToEntreprise(t.getId(), e.getId());
        var u = equipes.updateEquipe(new EquipeRequest(t.getId(), "Platform", "Monitoring"));
        assertEquals("Platform", u.getNom());
        assertEquals(e.getId(), u.getEntreprise().getId());
        assertThrows(ResponseStatusException.class, () -> equipes.updateEquipe(new EquipeRequest(null, "", "")));
        assertThrows(ResponseStatusException.class, () -> equipes.updateEquipe(new EquipeRequest(-1L, "", "")));
    }

    @Test void projectsAndDetailsHaveExplicitEditableFields() {
        var p = projets.addProjet(new ProjetRequest(999999L, "CI"));
        assertNotEquals(999999L, p.getId());
        assertEquals("CD", projets.updateProjet(new ProjetRequest(p.getId(), "CD")).getSujet());
        var d = details.addProjetDetaille(new ProjetDetailleRequest(999999L, "Pipeline", "Jenkins", 12000.0, LocalDate.of(2026,12,1)));
        assertNotEquals(999999L, d.getId());
        details.assignProjetDetailleToProjet(d.getId(), p.getId());
        var updated=details.updateProjetDetaille(new ProjetDetailleRequest(d.getId(), "Metrics", "Grafana", 8000.0, LocalDate.of(2026,12,2)));
        assertEquals("Grafana", updated.getTechnologie());
        assertEquals(p.getId(), updated.getProjet().getId());
        assertThrows(ResponseStatusException.class, () -> projets.updateProjet(new ProjetRequest(null, "")));
        assertThrows(ResponseStatusException.class, () -> projets.updateProjet(new ProjetRequest(-1L, "")));
        assertThrows(ResponseStatusException.class, () -> details.updateProjetDetaille(new ProjetDetailleRequest(null, "", "", 0.0, LocalDate.now())));
        assertThrows(ResponseStatusException.class, () -> details.updateProjetDetaille(new ProjetDetailleRequest(-1L, "", "", 0.0, LocalDate.now())));
    }
}