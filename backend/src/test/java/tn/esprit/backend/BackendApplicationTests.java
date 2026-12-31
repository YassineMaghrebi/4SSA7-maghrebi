package tn.esprit.backend;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.transaction.annotation.Transactional;
import tn.esprit.backend.entity.Entreprise;
import tn.esprit.backend.service.IEntrepriseService;
import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
class BackendApplicationTests {
    @Autowired IEntrepriseService service;

    @Test void contextLoads() {
        assertNotNull(service);
    }

    @Test void enterpriseCrudPersistsAndRetrieves() {
        Entreprise created = service.addEntreprise(Entreprise.builder()
                .nom("ESPRIT DevOps").adresse("Tunis").build());
        assertNotNull(created.getId());
        assertEquals("ESPRIT DevOps", service.getEntrepriseById(created.getId()).getNom());
        created.setAdresse("Ariana");
        assertEquals("Ariana", service.updateEntreprise(created).getAdresse());
        assertTrue(service.getAllEntreprises().stream().anyMatch(e -> e.getId().equals(created.getId())));
        service.deleteEntreprise(created.getId());
        assertNull(service.getEntrepriseById(created.getId()));
    }
}