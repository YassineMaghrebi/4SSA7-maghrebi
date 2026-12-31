package tn.esprit.backend.controller;

import java.time.LocalDate;

/** Only fields explicitly editable by clients are bound from HTTP. */
public final class ApiRequests {
    private ApiRequests() {}

    public record EntrepriseRequest(Long id, String nom, String adresse) {}
    public record EquipeRequest(Long id, String nom, String specialite) {}
    public record ProjetRequest(Long id, String sujet) {}
    public record ProjetDetailleRequest(Long id, String description, String technologie,
                                        Double coutProvisoire, LocalDate dateDebut) {}
}