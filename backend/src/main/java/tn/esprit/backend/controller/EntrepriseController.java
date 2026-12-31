package tn.esprit.backend.controller;

import lombok.AllArgsConstructor;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import tn.esprit.backend.controller.ApiRequests.EntrepriseRequest;
import tn.esprit.backend.entity.Entreprise;
import tn.esprit.backend.service.IEntrepriseService;

import java.util.List;

@RestController
@RequestMapping("/entreprise")
@AllArgsConstructor
public class EntrepriseController {

    IEntrepriseService entrepriseService;

    @PostMapping("/add")
    public Entreprise addEntreprise(@RequestBody EntrepriseRequest request) {
        Entreprise entity = new Entreprise();
        entity.setNom(request.nom());
        entity.setAdresse(request.adresse());
        return entrepriseService.addEntreprise(entity);
    }

    @PutMapping("/update")
    public Entreprise updateEntreprise(@RequestBody EntrepriseRequest request) {
        if (request.id() == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "ID required");
        Entreprise entity = entrepriseService.getEntrepriseById(request.id());
        if (entity == null) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Resource not found");
        entity.setNom(request.nom());
        entity.setAdresse(request.adresse());
        return entrepriseService.updateEntreprise(entity);
    }

    @DeleteMapping("/delete/{id}")
    public void deleteEntreprise(@PathVariable Long id) {
        entrepriseService.deleteEntreprise(id);
    }

    @GetMapping("/get/{id}")
    public Entreprise getEntrepriseById(@PathVariable Long id) {
        return entrepriseService.getEntrepriseById(id);
    }

    @GetMapping("/all")
    public List<Entreprise> getAllEntreprises() {
        return entrepriseService.getAllEntreprises();
    }
}
