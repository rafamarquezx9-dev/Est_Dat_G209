% Datos iniciales
xi = 0;
xf = 2;
x_anterior = xi; % Para el primer cálculo del error
iteracion = 1;

% Ciclo principal (se repetirá hasta que el error baje del 8%)
while (iteracion <= 5)

    % 1. Calcular xm (Punto medio)
    xm = (xi + xf) / 2;

    % 2. Calcular el error (Ecuación de la imagen)
    error = abs((xm - x_anterior) / xm) * 100;

    % 3. Mostrar resultados en consola
    fprintf('Iteración %d: xm = %.4f, Error = %.2f%%\n', iteracion, xm, error);

    % Condición de paro por error
    if error < 8
        disp('¡Error menor al 8%! Deteniendo cálculos.');
        break; % Rompe el ciclo
    end

    % 4. Evaluar la función para redefinir el intervalo
    f_xi = f(xi); % f(0) = -1
    f_xm = f(xm); % f(1) = -1

    % La lógica del cambio de signo
    if (f_xi * f_xm) > 0
        xi = xm; % El límite izquierdo se mueve a xm
    else
        xf = xm; % El límite derecho se mueve a xm
    end

    % Actualizamos variables para la siguiente vuelta
    x_anterior = xm;
    iteracion = iteracion + 1;
end
