package co.cash.api.controller;

import co.cash.api.model.Agenda;
import co.cash.api.repos.AgendaRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/agenda")
public class AgendaController {

    private final AgendaRepository agendaRepository;

    public AgendaController(AgendaRepository agendaRepository) {
        this.agendaRepository = agendaRepository;
    }

    @PostMapping
    public ResponseEntity<Agenda> agregar(@RequestBody Agenda agenda) {
        Agenda saved = agendaRepository.save(agenda);
        return ResponseEntity.ok(saved);
    }

    @GetMapping
    public ResponseEntity<List<Agenda>> consultar() {
        return ResponseEntity.ok(agendaRepository.findAll());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Agenda> consultarPorId(@PathVariable Integer id) {
        return agendaRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}")
    public ResponseEntity<Agenda> actualizar(@PathVariable Integer id, @RequestBody Agenda agenda) {
        return agendaRepository.findById(id)
                .map(existing -> {
                    existing.setFecha(agenda.getFecha());
                    existing.setAsunto(agenda.getAsunto());
                    existing.setActividad(agenda.getActividad());
                    return ResponseEntity.ok(agendaRepository.save(existing));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> eliminar(@PathVariable Integer id) {
        if (agendaRepository.existsById(id)) {
            agendaRepository.deleteById(id);
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.notFound().build();
    }
}
