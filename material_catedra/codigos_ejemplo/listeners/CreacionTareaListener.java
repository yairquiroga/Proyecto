package curso.flowable;

import org.flowable.engine.delegate.TaskListener;
import org.flowable.task.service.delegate.DelegateTask;

public class CreacionTareaListener implements TaskListener {

    @Override
    public void notify(DelegateTask task) {

        System.out.println("***** Asociar a TASK LISTENER *****");

    }
}