package curso.flowable;

import org.flowable.engine.delegate.DelegateExecution;
import org.flowable.engine.delegate.ExecutionListener;

public class InicioEjecutarOrden implements ExecutionListener {

    @Override
    public void notify(DelegateExecution execution) {

    	System.out.println("***** Asociar a Execution Listener *****");

    }
}
