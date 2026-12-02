function yi = InterpolacionLagrange(x, y, xi)
    n = length(x);
    yi = zeros(size(xi));
    for k = 1:length(xi)
        suma = 0;
        for i = 1:n
            Li = 1;
            for j = 1:n
                if i ~= j
                    Li = Li * (xi(k) - x(j)) / (x(i) - x(j));
                end
            end
            suma = suma + Li * y(i);
        end
        yi(k) = suma;
    end
end
