package curso.flowable;

import java.util.Scanner;

public class MainAutenticacion {

    public static void main(String[] args) {

        try (Scanner scanner = new Scanner(System.in)) {

            System.out.print("Usuario de Flowable: ");
            String usuario = scanner.nextLine().trim();

            // En la consola de Eclipse la contraseÃ±a queda visible.
            System.out.print("ContraseÃ±a: ");
            String password = scanner.nextLine();

            try {
                boolean valido =
                        AutenticacionFlowable.validarCredenciales(
                                usuario, password);

                if (valido) {
                    System.out.println(
                            "AutenticaciÃ³n correcta: " + usuario);
                } else {
                    System.out.println(
                            "Usuario o contraseÃ±a incorrectos.");
                }

            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                System.err.println("La consulta fue interrumpida.");

            } catch (Exception e) {
                System.err.println(
                        "No se pudo validar el ingreso: " + e.getMessage());
            }
        }
    }
}