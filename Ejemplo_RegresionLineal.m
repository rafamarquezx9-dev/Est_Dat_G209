% Ejemplo_RegresionLineal.m
% Script de ejemplo para la Tarea Auténtica Módulo 4
% Datos de la Tabla 4: ángulo de inclinación (x) y energía captada (y)

clc; clear; close all;

% 1. Datos de entrada (Tabla 4)
x = [10, 19, 31, 39, 49];
y = [20, 35, 49, 66, 79];

% 2. Llamada a la función de regresión lineal
[a1, a0] = RegresionLineal(x, y);

% 3. Mostrar resultados
fprintf('--- Regresión Lineal ---\n');
fprintf('Ecuación de la línea de mejor ajuste:\n');
fprintf('y = %.4f x + %.4f\n', a1, a0);

% 4. Generar puntos para la gráfica
x_grafica = linspace(min(x)-5, max(x)+5, 100);
y_grafica = a1 * x_grafica + a0;

% 5. Gráfica
figure;
plot(x, y, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r'); % Puntos originales
hold on;
plot(x_grafica, y_grafica, 'b-', 'LineWidth', 1.5); % Línea de mejor ajuste
title('Regresión Lineal: Energía Captada vs. Ángulo de Inclinación');
xlabel('Ángulo de inclinación (grados)');
ylabel('Energía captada (kWh)');
legend('Datos experimentales', 'Línea de mejor ajuste');
grid on;
hold off;

% 6. Análisis adicional: ¿La inclinación óptima está dentro del rango?
fprintf('\n--- Análisis ---\n');
fprintf('La pendiente (a1) es %.4f, lo que indica que por cada grado adicional\n', a1);
fprintf('de inclinación, la energía captada aumenta en promedio %.4f kWh.\n', a1);
fprintf('El intercepto (a0) es %.4f, que representa la energía teórica a 0 grados.\n', a0);
