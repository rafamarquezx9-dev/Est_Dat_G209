% RegresionLineal.m
% Función que implementa el método de regresión lineal por mínimos cuadrados
% Entradas:
%   x: vector de valores conocidos de x
%   y: vector de valores conocidos de y
% Salidas:
%   a1: pendiente de la línea de mejor ajuste
%   a0: intercepto de la línea de mejor ajuste

function [a1, a0] = RegresionLineal(x, y)
    n = length(x);

    % Cálculo de las sumatorias
    sum_x = sum(x);
    sum_y = sum(y);
    sum_xy = sum(x .* y);
    sum_x2 = sum(x .^ 2);

    % Cálculo de los coeficientes
    a1 = (n * sum_xy - sum_x * sum_y) / (n * sum_x2 - sum_x^2);
    a0 = (sum_y - a1 * sum_x) / n;
end
