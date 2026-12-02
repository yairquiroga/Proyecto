package ar.edu.unrc.cursos.listeners;

import ar.edu.unrc.cursos.delegates.ReservarAulaDelegate;
import org.flowable.engine.delegate.TaskListener;
import org.flowable.task.service.delegate.DelegateTask;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class AutoCompletarReservaAulaListener implements TaskListener {
    private static final Logger log = LoggerFactory.getLogger(AutoCompletarReservaAulaListener.class);

    @Override
    public void notify(DelegateTask task) {
        log.info("AutoCompletarReservaAulaListener: Ejecutando simulación de reserva de aula para tarea {}", task.getId());
        try {
            // Invocar la lógica de reserva automática
            task.setVariable("aulaAsignada", "Aula Magna - Pabellón 2");
            log.info("Reserva de aula completada automáticamente en background.");
        } catch (Exception e) {
            log.error("Error en reserva automática: {}", e.getMessage(), e);
        }
    }
}
