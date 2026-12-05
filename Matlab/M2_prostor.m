%==========================================================================
% Název souboru:   M2_prostor.m
% Autor:           Vit Fousek
% Verze:           1.0
% Datum:           30.11.2026
% Popis:
%   Vytvoreni prostoru okolo spojnic jezdcu pohyblivych os a koncoveho
%   bodu. Pokud se prostory obou deltabotu protnou, nastava kolize.
%==========================================================================

function M2_prostor(robot1,robot2,jzd1,jzd2,rozmer)

    
    krok = 10; % velikost jedne bunky mrizky v mm
    [X, Y, Z] = meshgrid(-400:krok:800, -500:krok:500, -500:krok:200);
                
    % Inicializace mapy: 0 = volno, 1 = kolize           prej takle to má být XD(1 = robot 1, 2 = robot 2, 3 = kolize
    mapa = zeros(size(X), 'uint8');

    r_bezp = 30; % poloměr ochranného obalu kolem ramen a efektoru [mm]
    obsazeno_R2 = false(size(X));
    obsazeno_R1 = false(size(X));

    % Příklad pro jednu úsečku ramene z bodu A = [Ax, Ay, Az] do B = [Bx, By, Bz]
    v1_1 = robot1+[-rozmer,0,0] - jzd1(1,:);
    v1_2 = robot1+[rozmer*cosd(60),rozmer*sind(60),0] - jzd1(2,:);
    v1_3 = robot1+[rozmer*cosd(60),-rozmer*sind(60),0] - jzd1(3,:);
    t1_1 = ((X - jzd1(1,1))*v1_1(1) + (Y - jzd1(1,2))*v1_1(2) + (Z - jzd1(1,3))*v1_1(3)) / sum(v1_1.^2);
    t1_2 = ((X - jzd1(2,1))*v1_2(1) + (Y - jzd1(2,2))*v1_2(2) + (Z - jzd1(2,3))*v1_2(3)) / sum(v1_2.^2);
    t1_3 = ((X - jzd1(3,1))*v1_3(1) + (Y - jzd1(3,2))*v1_3(2) + (Z - jzd1(3,3))*v1_3(3)) / sum(v1_3.^2);
        
    v2_1 = robot2+[rozmer,0,0] - jzd2(1,:);
    v2_2 = robot2+[-rozmer*cosd(60),-rozmer*sind(60),0] - jzd2(2,:);
    v2_3 = robot2+[-rozmer*cosd(60),rozmer*sind(60),0] - jzd2(3,:);
    t2_1 = ((X - jzd2(1,1))*v2_1(1) + (Y - jzd2(1,2))*v2_1(2) + (Z - jzd2(1,3))*v2_1(3)) / sum(v2_1.^2);
    t2_2 = ((X - jzd2(2,1))*v2_2(1) + (Y - jzd2(2,2))*v2_2(2) + (Z - jzd2(2,3))*v2_2(3)) / sum(v2_2.^2);
    t2_3 = ((X - jzd2(3,1))*v2_3(1) + (Y - jzd2(3,2))*v2_3(2) + (Z - jzd2(3,3))*v2_3(3)) / sum(v2_3.^2);


    % barvy = {[0.2 0.8 0.2], [0.7,0.7,0], [0.95 0.75 0.1], [0,0.7,0.7], [0.9 0.2 0.2]};
    % hodnoty_t = [0, 0.25, 0.5, 0.75, 1];
    % for i = 1:5
    %     fv_t = isosurface(X, Y, Z, t, hodnoty_t(i));
    %     patch(ax, fv_t, 'FaceColor', barvy{i}, 'EdgeColor', 'none', ...
    %         'FaceAlpha', 0.18, 'DisplayName', sprintf('Rovina t = %.1f', hodnoty_t(i)));
    % end
    t1_1 = max(0, min(1, t1_1)); % ořezání na úsečku <0, 1>
    t1_2 = max(0, min(1, t1_2));
    t1_3 = max(0, min(1, t1_3));

    t2_1 = max(0, min(1, t2_1)); % ořezání na úsečku <0, 1>
    t2_2 = max(0, min(1, t2_2));
    t2_3 = max(0, min(1, t2_3));

    d1_1 = sqrt((X - (jzd1(1,1) + t1_1*v1_1(1))).^2 + ...
        (Y - (jzd1(1,2) + t1_1*v1_1(2))).^2 + ...
        (Z - (jzd1(1,3) + t1_1*v1_1(3))).^2);
    d1_2 = sqrt((X - (jzd1(2,1) + t1_2*v1_2(1))).^2 + ...
        (Y - (jzd1(2,2) + t1_2*v1_2(2))).^2 + ...
        (Z - (jzd1(2,3) + t1_2*v1_2(3))).^2);
    d1_3 = sqrt((X - (jzd1(3,1) + t1_3*v1_3(1))).^2 + ...
        (Y - (jzd1(3,2) + t1_3*v1_3(2))).^2 + ...
        (Z - (jzd1(3,3) + t1_3*v1_3(3))).^2);

    d2_1 = sqrt((X - (jzd2(1,1) + t2_1*v2_1(1))).^2 + ...
        (Y - (jzd2(1,2) + t2_1*v2_1(2))).^2 + ...
        (Z - (jzd2(1,3) + t2_1*v2_1(3))).^2);
    d2_2 = sqrt((X - (jzd2(2,1) + t2_2*v2_2(1))).^2 + ...
        (Y - (jzd2(2,2) + t2_2*v2_2(2))).^2 + ...
        (Z - (jzd2(2,3) + t2_2*v2_2(3))).^2);
    d2_3 = sqrt((X - (jzd2(3,1) + t2_3*v2_3(1))).^2 + ...
        (Y - (jzd2(3,2) + t2_3*v2_3(2))).^2 + ...
        (Z - (jzd2(3,3) + t2_3*v2_3(3))).^2);

    obsazeno_R1 = obsazeno_R1 | (d1_1 <= r_bezp) | (d1_2 <= r_bezp) | (d1_3 <= r_bezp);
    obsazeno_R2 = obsazeno_R2 | (d2_1 <= r_bezp) | (d2_2 <= r_bezp) | (d2_3 <= r_bezp);

    mapa = obsazeno_R2 & obsazeno_R1;
        
    fv = isosurface(X, Y, Z, double(obsazeno_R2), 0.5);

    patch(fv, ...                   % h_obal2 = patch(fv, ...
        'FaceColor', 'g', ...       % barva obalu (modrá pro robota 1)
        'EdgeColor', 'none', ...    % bez čar mřížky
        'FaceAlpha', 0.05);         % průhlednost (0 = neviditelné, 1 = plné)

    fv1 = isosurface(X, Y, Z, double(obsazeno_R1), 0.5);

    patch(fv1, ...
        'FaceColor', 'b', ...       % barva obalu (modrá pro robota 1)
        'EdgeColor', 'none', ...    % bez čar mřížky
        'FaceAlpha', 0.05);         % průhlednost (0 = neviditelné, 1 = plné)

    kolize = isosurface(X, Y, Z, double(mapa), 0.5);

    k_obal = patch(kolize, ...
        'FaceColor', 'r', ...       % barva obalu (modrá pro robota 1)
        'EdgeColor', 'none', ...    % bez čar mřížky
        'FaceAlpha', 0.40);         % průhlednost (0 = neviditelné, 1 = plné)
    
    if any(mapa,"all")
        e = false;
        barva = 'r';
    else
        e = true;
        barva = [0,0.7,0];
    end
    title("Pozice robotu " + string(logical(e)),Color=barva)
    fontsize(12, "points");
end