% Programa para calcular el número de paneles solares por el método de bisección
% Basado en el modelo de la iniciativa "Sol del Norte", UNRC, 07/11/2026, SRMN

function paneles_biseccion()
    % --- Datos de Entrada ---
    Pp = 0.55;      % Potencia del panel en kW
    HSP = 5.2;      % Horas Sol Pico (h/día)
    eta = 0.82;     % Eficiencia global
    ft = 0.86;      % Factor de temperatura
    E_edificio = 50.34; % Consumo diario del edificio en kWh/día

    % --- Cálculo de la Energía por Panel ---
    Ep = Pp * HSP * eta * ft;
    fprintf('Energía generada por panel (Ep): %.4f kWh/día\n', Ep);
    
    % --- Definición de la función a resolver ---
    f = @(n) 0.030*n.^4 + Ep*n - E_edificio;

    % --- Parámetros del Método de Bisección ---
    a = 0;          % Límite inferior del intervalo
    b = 20;         % Límite superior del intervalo
    tol = 0.005;    % Tolerancia (0.5% de error)
    max_iter = 100; % Número máximo de iteraciones

    % --- Validación del Intervalo ---
    if f(a) * f(b) >= 0
        error('La función no cambia de signo en el intervalo [%d, %d]. El método de bisección no puede aplicarse.', a, b);
    end
    
    fprintf('\nIter\t a\t\t b\t\t xm\t\t f(xm)\t\t Error %%\n');
    fprintf('--------------------------------------------------------------------\n');

    xm_anterior = 0;
    error_porcentual = 100;
    iter = 0;

    % --- Ciclo While para el Método de Bisección ---
    while error_porcentual > tol && iter < max_iter
        iter = iter + 1;
        xm = (a + b) / 2; % Punto medio
        
        % Cálculo del error porcentual (evitando división por cero)
        if xm ~= 0
            error_porcentual = abs((xm - xm_anterior) / xm) * 100;
        end
        
        f_xm = f(xm);
        
        fprintf('%d\t %.4f\t %.4f\t %.4f\t %.4f\t %.4f\n', iter, a, b, xm, f_xm, error_porcentual);
        
        % Lógica de bisección
        if f(a) * f_xm < 0
            b = xm;
        else
            a = xm;
        end
        xm_anterior = xm;
    end
    
    % --- Resultados Finales ---
    fprintf('\n--- Resultado Final ---\n');
    fprintf('El número óptimo de paneles es: %.0f\n', round(xm));
    fprintf('Se encontró en %d iteraciones con un error del %.4f%%.\n', iter, error_porcentual);
    
    % --- Gráfica de la función y la raíz ---
    n_vals = linspace(0, 20, 100);
    f_vals = f(n_vals);
    figure;
    plot(n_vals, f_vals, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(xm, f(xm), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    yline(0, 'k--');
    title('Función de Energía vs. Número de Paneles');
    xlabel('Número de paneles (n)');
    ylabel('f(n) = Energía Generada - Energía Consumida');
    legend('f(n)', ['Raíz ≈ ', num2str(round(xm))]);
    grid on;
end