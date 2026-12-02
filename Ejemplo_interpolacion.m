clc; clear; close all;

% Datos de la Tabla 2
x = [1, 2, 4];
y = [5, 2, 3];

% Puntos a interpolar (días 3 y 7)
xi = [3, 7];

% Llamada a la función
yi = InterpolacionLagrange(x, y, xi);

% Mostrar resultados
fprintf('--- Interpolación de Lagrange ---\n');
fprintf('Día %d: Energía estimada = %.4f kWh\n', xi(1), yi(1));
fprintf('Día %d: Energía estimada = %.4f kWh\n', xi(2), yi(2));

% Gráfica
x_grafica = linspace(min(x)-1, max(x)+1, 100);
y_grafica = InterpolacionLagrange(x, y, x_grafica);

figure;
plot(x, y, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
hold on;
plot(x_grafica, y_grafica, 'b-', 'LineWidth', 1.5);
plot(xi, yi, 'gs', 'MarkerSize', 10, 'MarkerFaceColor', 'g');
title('Interpolación de Lagrange: Energía Captada vs. Día del Año');
xlabel('Día del año (x)');
ylabel('Energía captada (kWh)');
legend('Datos originales', 'Polinomio de Lagrange', 'Puntos interpolados');
grid on;
hold off;

% Extrapolación (días 120 y 240)
xi_ext = [120, 240];
yi_ext = InterpolacionLagrange(x, y, xi_ext);
fprintf('\n--- Extrapolación ---\n');
fprintf('Día %d: Energía estimada = %.4f kWh\n', xi_ext(1), yi_ext(1));
fprintf('Día %d: Energía estimada = %.4f kWh\n', xi_ext(2), yi_ext(2))
