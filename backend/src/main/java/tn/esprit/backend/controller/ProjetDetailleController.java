package tn.esprit.backend.controller;

import lombok.AllArgsConstructor;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import tn.esprit.backend.controller.ApiRequests.ProjetDetailleRequest;
import tn.esprit.backend.entity.ProjetDetaille;
import tn.esprit.backend.service.IProjetDetailleService;

import java.util.List;

@RestController
@RequestMapping("/projet-detaille")
@AllArgsConstructor
public class ProjetDetailleController {

    IProjetDetailleService projetDetailleService;

    @PostMapping("/add")
    public ProjetDetaille addProjetDetaille(@RequestBody ProjetDetailleRequest request) {
        ProjetDetaille entity = new ProjetDetaille();
        entity.setDescription(request.description());
        entity.setTechnologie(request.technologie());
        entity.setCoutProvisoire(request.coutProvisoire());
        entity.setDateDebut(request.dateDebut());
        return projetDetailleService.addProjetDetaille(entity);
    }

    @PutMapping("/update")
    public ProjetDetaille updateProjetDetaille(@RequestBody ProjetDetailleRequest request) {
        if (request.id() == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "ID required");
        ProjetDetaille entity = projetDetailleService.getProjetDetailleById(request.id());
        if (entity == null) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Resource not found");
        entity.setDescription(request.description());
        entity.setTechnologie(request.technologie());
        entity.setCoutProvisoire(request.coutProvisoire());
        entity.setDateDebut(request.dateDebut());
        return projetDetailleService.updateProjetDetaille(entity);
    }

    @DeleteMapping("/delete/{id}")
    public void deleteProjetDetaille(@PathVariable Long id) {
        projetDetailleService.deleteProjetDetaille(id);
    }

    @GetMapping("/get/{id}")
    public ProjetDetaille getProjetDetailleById(@PathVariable Long id) {
        return projetDetailleService.getProjetDetailleById(id);
    }

    @GetMapping("/all")
    public List<ProjetDetaille> getAllProjetsDetailles() {
        return projetDetailleService.getAllProjetsDetailles();
    }

    @GetMapping("/by-projet/{projetId}")
    public List<ProjetDetaille> getProjetDetaillesByProjet(@PathVariable Long projetId) {
        return projetDetailleService.getProjetDetaillesByProjet(projetId);
    }

    @PutMapping("/assign-projet/{projetDetailleId}/{projetId}")
    public ProjetDetaille assignProjetDetailleToProjet(@PathVariable Long projetDetailleId, @PathVariable Long projetId) {
        return projetDetailleService.assignProjetDetailleToProjet(projetDetailleId, projetId);
    }
}
