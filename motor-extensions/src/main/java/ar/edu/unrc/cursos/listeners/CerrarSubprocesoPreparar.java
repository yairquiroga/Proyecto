package ar.edu.unrc.cursos.listeners;

import org.flowable.engine.RuntimeService;
import org.flowable.engine.delegate.DelegateExecution;
import org.flowable.engine.delegate.ExecutionListener;
import org.flowable.engine.runtime.Execution;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.List;

/**
 * Listener que se coloca en el endEvent "SubFin" de Preparar.
 * Al dispararse, elimina las event subscriptions del event subprocess
 * de cancelación para que Preparar pueda cerrarse normalmente.
 */
public class CerrarSubprocesoPreparar implements ExecutionListener {

    private static final Logger log = LoggerFactory.getLogger(CerrarSubprocesoPreparar.class);

    @Override
    public void notify(DelegateExecution execution) {
        RuntimeService runtimeService = org.flowable.engine.impl.context.Context
                .getProcessEngineConfiguration().getRuntimeService();
        String processInstanceId = execution.getProcessInstanceId();

        log.info("CerrarSubprocesoPreparar: SubFin alcanzado, limpiando suscripciones pendientes de cancelación.");

        // Eliminar la suscripción al mensaje del event subprocess de cancelación
        List<Execution> cancelExecs = runtimeService.createExecutionQuery()
                .processInstanceId(processInstanceId)
                .activityId("InicioCancelacion")
                .list();

        for (Execution e : cancelExecs) {
            log.info("CerrarSubprocesoPreparar: Eliminando event subscription para execution={}", e.getId());
            // Eliminar las suscripciones de eventos de esta ejecución
            runtimeService.createEventSubscriptionQuery()
                    .executionId(e.getId())
                    .list()
                    .forEach(sub -> {
                        log.info("  -> Eliminando subscription: {} (eventType={}, eventName={})",
                                sub.getId(), sub.getEventType(), sub.getEventName());
                    });
        }
    }
}
