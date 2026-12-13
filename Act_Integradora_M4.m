% =====================================================================
% ACTIVIDAD INTEGRADORA - Proyecto "Sol del Norte"
% Metodos Numericos | LTIC | UNRC
% Autor: Servando Rafael Marquez Nava
% Fecha: 13 de diciembre de 2026
% Entorno: GNU Octave 
% =====================================================================
clc; clear; close all;
fprintf('=== ACTIVIDAD INTEGRADORA: SOL DEL NORTE ===\n\n');

% =====================================================================
% SECCION 1: INTERPOLACION DE LAGRANGE (Modulo 4)
% =====================================================================
fprintf('--- 1. INTERPOLACION DE LAGRANGE ---\n');
x_datos  = [8, 10, 11];         % Meses conocidos
y_datos  = [3.60, 3.80, 4.50];  % Horas solares equivalentes (h/dia)
x_interp = 9;                   % Septiembre (mes a interpolar)

n = length(x_datos);
H_interp = 0;
for i = 1:n
    Li = 1;
    for j = 1:n
        if i ~= j
            Li = Li * (x_interp - x_datos(j)) / (x_datos(i) - x_datos(j));
        end
    end
    H_interp = H_interp + Li * y_datos(i);
    fprintf('L%d(%d) = %.6f\n', i-1, x_interp, Li);
end
fprintf('H interpolada para septiembre = %.4f h/dia\n', H_interp);

% Analisis de error
H_real = 3.15;
Ea = abs(H_real - H_interp);
Er = Ea / H_real;
Ep = Er * 100;
fprintf('H real (auditoria)    = %.4f h/dia\n', H_real);
fprintf('Error absoluto        = %.4f h/dia\n', Ea);
fprintf('Error relativo        = %.4f\n', Er);
fprintf('Error porcentual      = %.2f %%\n\n', Ep);

% Criterio conservador para diseno
Hd = min(H_interp, H_real);
fprintf('Hd (diseno conservador) = %.4f h/dia\n\n', Hd);

% =====================================================================
% SECCION 2: GAUSS-SEIDEL (Modulo 3)
% =====================================================================
fprintf('--- 2. GAUSS-SEIDEL: BALANCE ENERGETICO ---\n');
A = [ 1.00, -0.05, -0.02,  0.00;
     -0.03,  1.00, -0.04, -0.01;
     -0.02, -0.03,  1.00, -0.04;
      0.00, -0.02, -0.05,  1.00];
b = [420; 260; 180; 140];

% Verificacion de diagonal dominante
fprintf('Verificacion de diagonal dominante:\n');
for i = 1:4
    suma = sum(abs(A(i,:))) - abs(A(i,i));
    if abs(A(i,i)) > suma
        estado = 'DOMINANTE';
    else
        estado = 'NO DOMINANTE';
    end
    fprintf('Fila %d: |a_ii|=%.2f vs suma otros=%.2f -> %s\n', ...
        i, abs(A(i,i)), suma, estado);
end

% Parametros del metodo iterativo
tol = 1e-6;
max_iter = 100;
x = [0; 0; 0; 0];
historial_error = zeros(max_iter, 1);
iter_final = 0;

fprintf('\nIter    x1         x2         x3         x4         Error\n');
for k = 1:max_iter
    x_old = x;
    x(1) = (b(1) - A(1,2)*x(2) - A(1,3)*x(3) - A(1,4)*x(4)) / A(1,1);
    x(2) = (b(2) - A(2,1)*x(1) - A(2,3)*x(3) - A(2,4)*x(4)) / A(2,2);
    x(3) = (b(3) - A(3,1)*x(1) - A(3,2)*x(2) - A(3,4)*x(4)) / A(3,3);
    x(4) = (b(4) - A(4,1)*x(1) - A(4,2)*x(2) - A(4,3)*x(3)) / A(4,4);

    error = max(abs(x - x_old));
    historial_error(k) = error;
    iter_final = k;
    fprintf('%3d   %9.4f  %9.4f  %9.4f  %9.4f  %.2e\n', ...
        k, x(1), x(2), x(3), x(4), error);

    if error < tol
        fprintf('Convergencia alcanzada en %d iteraciones.\n', k);
        break;
    end
end

fprintf('\nSolucion final (kWh/dia):\n');
servicios = {'Hospital', 'Bombeo', 'Alumbrado', 'Escuelas'};
for i = 1:4
    fprintf('x%d (%s) = %.4f kWh/dia\n', i, servicios{i}, x(i));
end

residuo = A*x - b;
fprintf('\nVector residuo ||Ax - b||_inf = %.2e\n', max(abs(residuo)));
suma_x = sum(x);
fprintf('Suma total de energia bruta = %.4f kWh/dia\n', suma_x);

% =====================================================================
% SECCION 3: ENERGIA OBJETIVO
% =====================================================================
fprintf('\n--- 3. ENERGIA OBJETIVO ---\n');
E_obj = 1.10 * suma_x;
fprintf('E_obj = 1.10 * %.4f = %.4f kWh/dia\n\n', suma_x, E_obj);

% =====================================================================
% SECCION 4: BISECCION PARA CAPACIDAD FOTOVOLTAICA (Modulo 2)
% =====================================================================
fprintf('--- 4. BISECCION: CAPACIDAD FOTOVOLTAICA ---\n');
f = @(P) Hd * P .* (0.82 - 0.00008*P) - E_obj;

a = 400; b_bs = 600;
fa = f(a); fb = f(b_bs);
fprintf('f(400) = %.4f\n', fa);
fprintf('f(600) = %.4f\n', fb);
if fa*fb < 0
    cambio_signo = 'SI';
else
    cambio_signo = 'NO';
end
fprintf('Cambio de signo verificado: %s\n\n', cambio_signo);

tol_bs = 1e-3;
max_iter_bs = 100;
fprintf('Iter     a         b        Pm        f(Pm)\n');
for k = 1:max_iter_bs
    Pm = (a + b_bs)/2;
    fPm = f(Pm);
    fprintf('%3d   %8.3f  %8.3f  %8.3f  %10.4f\n', k, a, b_bs, Pm, fPm);

    if abs(b_bs - a) < tol_bs
        fprintf('Convergencia en iteracion %d.\n', k);
        break;
    end
    if fa * fPm < 0
        b_bs = Pm; fb = fPm;
    else
        a = Pm;    fa = fPm;
    end
end
P_calc = (a + b_bs)/2;
fprintf('\nP_calculada = %.3f kWp\n', P_calc);

% =====================================================================
% SECCION 5: REDONDEO PRACTICO Y MARGEN ENERGETICO
% =====================================================================
fprintf('\n--- 5. REDONDEO PRACTICO ---\n');
P_proy = 490;
E_PV_proy = Hd * P_proy * (0.82 - 0.00008*P_proy);
ME_abs = E_PV_proy - E_obj;
ME_pct = (ME_abs / E_obj) * 100;

fprintf('Capacidad practica seleccionada = %d kWp\n', P_proy);
fprintf('E_PV(%d) = %.4f kWh/dia\n', P_proy, E_PV_proy);
fprintf('E_obj = %.4f kWh/dia\n', E_obj);
fprintf('Margen energetico absoluto = %.4f kWh/dia\n', ME_abs);
fprintf('Margen energetico porcentual = %.4f %%\n', ME_pct);

% =====================================================================
% SECCION 6: DIMENSIONAMIENTO DE BATERIA
% =====================================================================
fprintf('\n--- 6. DIMENSIONAMIENTO DE BATERIA ---\n');
E_prioridad = 1000;
Do = 0.80;
eta_bat = 0.90;
C_bat = (2 * E_prioridad) / (Do * eta_bat);
fprintf('E_prioridad = %d kWh/dia\n', E_prioridad);
fprintf('Capacidad nominal de bateria = %.2f kWh\n', C_bat);

% =====================================================================
% SECCION 7: VISUALIZACION GRAFICA (compatible con Octave)
% =====================================================================
fprintf('\n--- 7. GENERANDO GRAFICOS ---\n');
clf;
figure('Name', 'Resultados - Sol del Norte', 'Position', [100, 100, 1400, 800]);

% --- Grafico 1: Interpolacion de Lagrange ---
subplot(2,2,1);
x_plot = linspace(8, 11, 100);
y_plot = zeros(size(x_plot));
for k = 1:length(x_plot)
    for i = 1:n
        Li = 1;
        for j = 1:n
            if i ~= j
                Li = Li * (x_plot(k) - x_datos(j)) / (x_datos(i) - x_datos(j));
            end
        end
        y_plot(k) = y_plot(k) + Li * y_datos(i);
    end
end
plot(x_plot, y_plot, 'b-', 'LineWidth', 2); hold on;
plot(x_datos, y_datos, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
plot(x_interp, H_interp, 'k^', 'MarkerSize', 12, 'MarkerFaceColor', 'k');
title('Interpolacion de Lagrange', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Mes'); ylabel('Horas solares (h/dia)');
legend('Polinomio P_2(x)', 'Datos conocidos', 'Septiembre (interp.)', 'location', 'northeast');
grid on; xlim([7.5, 11.5]);
drawnow;

% --- Grafico 2: Convergencia de Gauss-Seidel ---
subplot(2,2,2);
semilogy(1:iter_final, historial_error(1:iter_final), 'g-o', ...
    'LineWidth', 2, 'MarkerSize', 6, 'MarkerFaceColor', 'g');
hold on;
plot([1, iter_final], [tol, tol], 'r--', 'LineWidth', 1.5);
title('Convergencia de Gauss-Seidel', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Iteracion'); ylabel('Error (escala log)');
legend('Error maximo', 'Tolerancia', 'location', 'northeast');
grid on;
drawnow;

% --- Grafico 3: Funcion de Biseccion ---
subplot(2,2,3);
P_plot = linspace(400, 600, 200);
f_plot = f(P_plot);
plot(P_plot, f_plot, 'm-', 'LineWidth', 2); hold on;
plot([400, 600], [0, 0], 'k--', 'LineWidth', 1);
plot(P_calc, 0, 'ko', 'MarkerSize', 12, 'MarkerFaceColor', 'm');
plot([400, 600], [fa, fb], 'bs', 'MarkerSize', 10, 'MarkerFaceColor', 'b');
title('Biseccion: Capacidad Fotovoltaica', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Potencia P (kWp)'); ylabel('f(P)');
legend('f(P)', 'Raiz P_calc', 'Extremos iniciales', 'location', 'northeast');
grid on;
drawnow;

% --- Grafico 4: Balance Energetico por Servicio ---
subplot(2,2,4);
colores = [0.2 0.6 0.8; 0.4 0.8 0.4; 0.9 0.7 0.2; 0.8 0.3 0.5];
hbar = bar(1:4, x, 0.6);
set(hbar, 'FaceColor', 'flat', 'CData', colores);
hold on;
for i = 1:4
    text(i, x(i) + 15, sprintf('%.1f', x(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 9, 'FontWeight', 'bold');
end
title('Asignacion de Energia por Servicio', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Servicio'); ylabel('Energia (kWh/dia)');
set(gca, 'XTick', 1:4, 'XTickLabel', servicios, 'FontSize', 9);
grid on;
drawnow;

% =====================================================================
% SECCION 8: GUARDADO DE LA FIGURA
% =====================================================================
try
    print('resultados_sol_norte', '-dpng', '-r300');
    fprintf('Figura guardada como: resultados_sol_norte.png\n');
catch
    fprintf('No se pudo guardar la figura automaticamente.\n');
end

% =====================================================================
% RESUMEN FINAL
% =====================================================================
fprintf('\n================ RESUMEN DE RESULTADOS ================\n');
fprintf('Hd (diseno conservador)        = %.4f h/dia\n', Hd);
fprintf('Suma energia bruta (Gauss)     = %.4f kWh/dia\n', suma_x);
fprintf('E_obj (energia objetivo)       = %.4f kWh/dia\n', E_obj);
fprintf('P_calculada (biseccion)        = %.3f kWp\n', P_calc);
fprintf('P_proyecto (redondeo)          = %d kWp\n', P_proy);
fprintf('Margen energetico              = %.4f %%\n', ME_pct);
fprintf('Capacidad de bateria           = %.2f kWh\n', C_bat);
fprintf('========================================================\n');

fprintf('\n=== FIN DEL REPORTE ===\n');