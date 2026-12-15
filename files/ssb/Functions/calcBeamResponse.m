function[y,V,M] = calcBeamResponse(Loadtype,x,w,L,E,I,a_ratio)
%calculates deflection, shear, and bending moment

P = w;
y = zeros(size(x));
V = zeros(size(x));
M = zeros(size(x));

if Loadtype == 1
    % uniformly distributed load
    y = (-w.*x.*(L.^3-2.*x.^2.*L+x.^3))./(24*E*I);
    V = -w.*(L./2-x);
    M = .5.*w.*(L.*x-x.^2);
elseif Loadtype == 2
    % Point Load at Center
    for k = 1:length(x)
        xk = x(k);
        if xk <= L/2
            y(k) =-P.*xk.*(3.*L.^2-4.*xk.^2)./(48*E*I);
            V(k) = P./2;
            M(k) = P.*xk./2;
        elseif xk > L/2 %%%% Showed x > L/2
            xr = L - xk;
            y(k) = -P.*xr.*(3.*L.^2-4.*xr.^2)./(48*E*I);
            V(k) = -P./2;
            M(k) = P.*(L-xk)./2; %%%% Changed M(x)
        end
    end
elseif Loadtype == 3
    %Point Load at Any Point
    a = a_ratio * L;
    b = L - a;
    for k = 1:length(x)
        xk = x(k);
        if xk <= a
            y(k) = -P.*b.*xk.*(L.^2-b.^2-xk.^2)./(6*E*I*L);
            V(k) = (P.*b)./L;
            M(k) = (P.* b.*xk)./L;
        else 
            y(k) = -P.*a.*(L-xk).*(2.*L.*xk-xk.^2-a.^2)./(6*E*I*L);
            V(k) = (-P.*a)./L;
            M(k) = ((P.*a.*b)./(a-L)).*(xk./L-1); 
        end
    end
end
