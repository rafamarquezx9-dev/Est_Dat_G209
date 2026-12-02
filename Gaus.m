% ===========================================================
% Balance energético comunitario - Método de Gauss-Jordan
% Proyecto "Ciudad Solar" - Incidente crítico
% ===========================================================
clc; clear; close all;

% Matriz de coeficientes A y vector b
A = [1, 1, 1;
     16, 50, 80;
     1, -1, -1];
b = [200; 7500; 0];

% Matriz aumentada
Ab = [A, b];
n = size(A, 1);

fprintf('Matriz aumentada inicial [A|b]:\n');
disp(Ab);

% Gauss-Jordan con pivoteo parcial
for k = 1:n
    % Pivoteo parcial: buscar el máximo en valor absoluto en la columna k
    [~, idx] = max(abs(Ab(k:n, k)));
    idx = idx + k - 1;
    if idx ~= k
        Ab([k, idx], :) = Ab([idx, k], :);  % intercambiar filas
        fprintf('Intercambio de filas F%d <-> F%d\n', k, idx);
    end

    % Normalizar fila pivote
    pivote = Ab(k, k);
    if abs(pivote) < 1e-12
        error('Pivote casi nulo en columna %d. El sistema puede ser singular.', k);
    end
    Ab(k, :) = Ab(k, :) / pivote;

    % Eliminación en todas las demás filas
    for i = 1:n
        if i ~= k
            factor = Ab(i, k);
            Ab(i, :) = Ab(i, :) - factor * Ab(k, :);
        end
    end
    fprintf('\nMatriz después del paso %d:\n', k);
    disp(Ab);
end

% Solución
x = Ab(:, end);
fprintf('\n=== Solución del sistema ===\n');
fprintf('x1 (Hospital/Salud pública): %.6f kWh/día\n', x(1));
fprintf('x2 (Bombeo/Alumbrado):       %.6f kWh/día\n', x(2));
fprintf('x3 (Escuelas/Transporte):    %.6f kWh/día\n', x(3));

% Verificación: residuo r = A*x - b
residuo = A * x - b;
fprintf('\n=== Residuos (A*x - b) ===\n');
fprintf('r1 = %.6e\n', residuo(1));
fprintf('r2 = %.6e\n', residuo(2));
fprintf('r3 = %.6e\n', residuo(3));
fprintf('Norma infinito del residuo: %.6e\n', norm(residuo, inf));

% Verificación de la solución esperada
x_esperado = [100; 70; 30];
error_abs = abs(x - x_esperado);
fprintf('\n=== Error absoluto respecto a solución esperada ===\n');
fprintf('e1 = %.6e, e2 = %.6e, e3 = %.6e\n', error_abs(1), error_abs(2), error_abs(3));

% Gráfica de asignación energética
figure;
bar(x, 'FaceColor', [0.2 0.6 0.8]);
set(gca, 'XTickLabel', {'Hospital', 'Bombeo/Alumbrado', 'Escuelas/Transporte'});
ylabel('Energía asignada (kWh/día)');
title('Distribución energética por nodo de carga - Ciudad Solar');
grid on;
for i = 1:n
    text(i, x(i) + 2, sprintf('%.0f', x(i)), 'HorizontalAlignment', 'center');
end
