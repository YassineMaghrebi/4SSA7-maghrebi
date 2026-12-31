package tn.esprit.backend.controller;

import lombok.AllArgsConstructor;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import tn.esprit.backend.controller.ApiRequests.ProjetRequest;
import tn.esprit.backend.entity.Projet;
import tn.esprit.backend.service.IProjetService;

import java.util.List;

@RestController
@RequestMapping("/projet")
@AllArgsConstructor
public class ProjetController {

    IProjetService projetService;

    @PostMapping("/add")
    public Projet addProjet(@RequestBody ProjetRequest request) {
        Projet entity = new Projet();
        entity.setSujet(request.sujet());
        return projetService.addProjet(entity);
    }

    @PutMapping("/update")
    public Projet updateProjet(@RequestBody ProjetRequest request) {
        if (request.id() == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "ID required");
        Projet entity = projetService.getProjetById(request.id());
        if (entity == null) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Resource not found");
        entity.setSujet(request.sujet());
        return projetService.updateProjet(entity);
    }

    @DeleteMapping("/delete/{id}")
    public void deleteProjet(@PathVariable Long id) {
        projetService.deleteProjet(id);
    }

    @GetMapping("/get/{id}")
    public Projet getProjetById(@PathVariable Long id) {
        return projetService.getProjetById(id);
    }

    @GetMapping("/all")
    public List<Projet> getAllProjets() {
        return projetService.getAllProjets();
    }
}
