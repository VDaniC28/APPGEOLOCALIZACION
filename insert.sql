-- ============================================
-- INSERCIÓN DE DATOS PARA ETECSA
-- Actualizado con columna 'active' en bus_stops
-- ============================================

-- 1. Insertar las rutas de transporte de ETECSA
INSERT INTO transport_routes (name, description, coordinates, distance_km, estimated_duration_min, active) VALUES
(
    'ETECSA - Terminal El Cortijo → El Porvenir → Jaime Blanco (Ida)',
    'Ruta principal ETECSA: Terminal El Cortijo - El Porvenir - Jaime Blanco. Cubre 84 paradas principales',
    '[
        [-79.028611, -8.111944],
        [-79.031667, -8.109167],
        [-79.034722, -8.106389],
        [-79.038611, -8.114722],
        [-79.035556, -8.112500],
        [-79.032500, -8.110278]
    ]'::jsonb,
    15.2,
    55,
    true
),
(
    'ETECSA - Terminal El Cortijo → Óvalo Larco',
    'Ruta ETECSA: Terminal El Cortijo - Óvalo Larco. Cubre 54 paradas principales',
    '[
        [-79.028611, -8.111944],
        [-79.030000, -8.110000],
        [-79.032000, -8.108000],
        [-79.034000, -8.106000]
    ]'::jsonb,
    12.8,
    45,
    true
),
(
    'ETECSA - Terminal El Cortijo → El Porvenir → Jaime Blanco (Completa)',
    'Ruta completa ETECSA: Terminal El Cortijo - El Porvenir - Jaime Blanco. Cubre 154 paradas',
    '[
        [-79.028611, -8.111944],
        [-79.031667, -8.109167],
        [-79.034722, -8.106389],
        [-79.038611, -8.114722],
        [-79.040000, -8.116000],
        [-79.042000, -8.118000]
    ]'::jsonb,
    18.5,
    65,
    true
);

-- 2. Insertar la empresa de transporte ETECSA
DO $$
DECLARE
    ruta1_id UUID;
    ruta2_id UUID;
    ruta3_id UUID;
BEGIN
    SELECT id INTO ruta1_id FROM transport_routes WHERE name = 'ETECSA - Terminal El Cortijo → El Porvenir → Jaime Blanco (Ida)' LIMIT 1;
    SELECT id INTO ruta2_id FROM transport_routes WHERE name = 'ETECSA - Terminal El Cortijo → Óvalo Larco' LIMIT 1;
    SELECT id INTO ruta3_id FROM transport_routes WHERE name = 'ETECSA - Terminal El Cortijo → El Porvenir → Jaime Blanco (Completa)' LIMIT 1;

    INSERT INTO transport_companies (route_id, name, route_name, frequency_min, fare, phone, email, reliability_score, active) VALUES
    (ruta1_id, 'Empresa de Transporte El Cortijo S.A. - ETECSA', 'Terminal El Cortijo - El Porvenir - Jaime Blanco (Ida)', 8, 2.00, '+51 44 123456', 'informes@etecsa.com.pe', 0.88, true),
    (ruta2_id, 'Empresa de Transporte El Cortijo S.A. - ETECSA', 'Terminal El Cortijo - Óvalo Larco', 10, 2.00, '+51 44 123456', 'informes@etecsa.com.pe', 0.85, true),
    (ruta3_id, 'Empresa de Transporte El Cortijo S.A. - ETECSA', 'Terminal El Cortijo - El Porvenir - Jaime Blanco (Completa)', 12, 2.00, '+51 44 123456', 'informes@etecsa.com.pe', 0.82, true);
END $$;

-- 3. Insertar paradas de bus (ACTUALIZADO con columna 'active')
DO $$
DECLARE
    ruta1_id UUID;
    ruta2_id UUID;
    ruta3_id UUID;
BEGIN
    SELECT id INTO ruta1_id FROM transport_routes WHERE name = 'ETECSA - Terminal El Cortijo → El Porvenir → Jaime Blanco (Ida)' LIMIT 1;
    SELECT id INTO ruta2_id FROM transport_routes WHERE name = 'ETECSA - Terminal El Cortijo → Óvalo Larco' LIMIT 1;
    SELECT id INTO ruta3_id FROM transport_routes WHERE name = 'ETECSA - Terminal El Cortijo → El Porvenir → Jaime Blanco (Completa)' LIMIT 1;

    -- Paradas para Ruta 1 (CON COLUMNA 'active')
    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    ('Terminal El Cortijo', -8.128056, -79.042778, 'Terminal Principal El Cortijo', ruta1_id, true, true, true),
    ('Ave. Jaime Blanco/Salazar Bondy', -8.115000, -79.035000, 'Av. Jaime Blanco con Salazar Bondy', ruta1_id, false, true, true),
    ('Ave. Jaime Blanco / Calle Basadre', -8.113611, -79.033889, 'Av. Jaime Blanco con Calle Basadre', ruta1_id, false, true, true),
    ('Avenida Jaime Blanco, 2209', -8.112500, -79.032500, 'Av. Jaime Blanco 2209', ruta1_id, false, false, true),
    ('Avenida Jaime Blanco, 2001', -8.111944, -79.031667, 'Av. Jaime Blanco 2001', ruta1_id, false, false, true),
    ('Avenida Jaime Blanco, 1773', -8.111389, -79.030833, 'Av. Jaime Blanco 1773', ruta1_id, false, false, true),
    ('Avenida Jaime Blanco, 1609', -8.110833, -79.030000, 'Av. Jaime Blanco 1609', ruta1_id, false, false, true),
    ('Avenida Jaime Blanco, 1455', -8.110278, -79.029167, 'Av. Jaime Blanco 1455', ruta1_id, false, false, true),
    ('Santa Ana 533', -8.109722, -79.028333, 'Santa Ana 533', ruta1_id, false, false, true),
    ('Calle Rafael Ramirez De Avellano, 1321', -8.109167, -79.027500, 'Calle Rafael Ramirez De Avellano 1321', ruta1_id, false, false, true),
    ('Avenida Sánchez Carrión, 1007', -8.108611, -79.026667, 'Av. Sánchez Carrión 1007', ruta1_id, false, false, true),
    ('Avenida Sánchez Carrión, 809', -8.108056, -79.025833, 'Av. Sánchez Carrión 809', ruta1_id, false, false, true),
    ('Hermanos Angulo 707', -8.107500, -79.025000, 'Hermanos Angulo 707', ruta1_id, false, false, true),
    ('Hermanos Angulo 509', -8.106944, -79.024167, 'Hermanos Angulo 509', ruta1_id, false, false, true),
    ('Avenida Pumacahua, 1311', -8.106389, -79.023333, 'Av. Pumacahua 1311', ruta1_id, false, false, true),
    ('Hospital Regional', -8.115833, -79.039444, 'Frente al Hospital Regional', ruta1_id, false, true, true),
    ('Universidad Nacional De Trujillo', -8.112500, -79.035556, 'Entrada Principal UNT', ruta1_id, false, true, true),
    ('Avenida Juan Pablo II, 212', -8.110000, -79.037000, 'Av. Juan Pablo II 212', ruta1_id, false, false, true),
    ('Avenida América Sur, 4416', -8.105000, -79.040000, 'Av. América Sur 4416', ruta1_id, false, false, true),
    ('Avenida América Sur, 1315', -8.100000, -79.038000, 'Av. América Sur 1315', ruta1_id, false, false, true),
    ('Avenida César Vallejo, 1361', -8.098000, -79.036000, 'Av. César Vallejo 1361', ruta1_id, false, false, true),
    ('Las Esmeraldas, 532', -8.096000, -79.034000, 'Las Esmeraldas 532', ruta1_id, false, false, true),
    ('Avenida Pumacahua, 1566', -8.094000, -79.032000, 'Av. Pumacahua 1566', ruta1_id, false, false, true);

    -- Paradas para Ruta 2 (CON COLUMNA 'active')
    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    ('Terminal El Cortijo', -8.128056, -79.042778, 'Terminal Principal El Cortijo', ruta2_id, true, true, true),
    ('Calle Sánchez / Calle Capirona', -8.126000, -79.041000, 'Calle Sánchez con Capirona', ruta2_id, false, false, true),
    ('Jr. Castilla / Calle Salazar', -8.124000, -79.039000, 'Jr. Castilla con Calle Salazar', ruta2_id, false, false, true),
    ('Centro De Salud', -8.122000, -79.037000, 'Centro de Salud El Cortijo', ruta2_id, false, true, true),
    ('San Valentin', -8.120000, -79.035000, 'Zona San Valentin', ruta2_id, false, false, true),
    ('Avenida Jaime Blanco, 2001', -8.111944, -79.031667, 'Av. Jaime Blanco 2001', ruta2_id, false, false, true),
    ('Avenida Jaime Blanco, 1609', -8.110833, -79.030000, 'Av. Jaime Blanco 1609', ruta2_id, false, false, true),
    ('Ramon Castilla 275', -8.109000, -79.028000, 'Ramon Castilla 275', ruta2_id, false, false, true),
    ('Hermanos Angulo 509', -8.106944, -79.024167, 'Hermanos Angulo 509', ruta2_id, false, false, true),
    ('Ave. César Vallejo / Calle Las Turmalinas', -8.105000, -79.022000, 'Av. César Vallejo con Las Turmalinas', ruta2_id, false, true, true),
    ('Avenida César Vallejo, 1797', -8.103000, -79.020000, 'Av. César Vallejo 1797', ruta2_id, false, false, true),
    ('Avenida América Sur, 490', -8.101000, -79.018000, 'Av. América Sur 490', ruta2_id, false, false, true),
    ('Avenida América Sur, 1386', -8.099000, -79.016000, 'Av. América Sur 1386', ruta2_id, false, false, true),
    ('Avenida América Sur, 2156', -8.097000, -79.014000, 'Av. América Sur 2156', ruta2_id, false, false, true),
    ('Avenida América Sur, 2860', -8.095000, -79.012000, 'Av. América Sur 2860', ruta2_id, false, false, true),
    ('Óvalo Larco', -8.090000, -79.008000, 'Óvalo Larco - Punto final', ruta2_id, false, true, true);

    -- Paradas para Ruta 3 (CON COLUMNA 'active')
    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    ('Terminal El Cortijo', -8.128056, -79.042778, 'Terminal Principal El Cortijo', ruta3_id, true, true, true),
    ('Calle Sánchez / Calle Capirona', -8.126000, -79.041000, 'Calle Sánchez con Capirona', ruta3_id, false, false, true),
    ('Ave. Jaime Blanco/Salazar Bondy', -8.115000, -79.035000, 'Av. Jaime Blanco con Salazar Bondy', ruta3_id, false, true, true),
    ('Centro De Salud', -8.122000, -79.037000, 'Centro de Salud El Cortijo', ruta3_id, false, true, true),
    ('San Valentin', -8.120000, -79.035000, 'Zona San Valentin', ruta3_id, false, false, true),
    ('Avenida Jaime Blanco, 2001', -8.111944, -79.031667, 'Av. Jaime Blanco 2001', ruta3_id, false, false, true),
    ('Avenida Jaime Blanco, 1609', -8.110833, -79.030000, 'Av. Jaime Blanco 1609', ruta3_id, false, false, true),
    ('Santa Ana 533', -8.109722, -79.028333, 'Santa Ana 533', ruta3_id, false, false, true),
    ('Hospital Regional', -8.115833, -79.039444, 'Frente al Hospital Regional', ruta3_id, false, true, true),
    ('Universidad Nacional De Trujillo', -8.112500, -79.035556, 'Entrada Principal UNT', ruta3_id, false, true, true),
    ('Avenida Juan Pablo II, 745', -8.108000, -79.040000, 'Av. Juan Pablo II 745', ruta3_id, false, false, true),
    ('Avenida América Sur, 3500', -8.104000, -79.042000, 'Av. América Sur 3500', ruta3_id, false, false, true),
    ('Avenida América Sur, 2507', -8.100000, -79.044000, 'Av. América Sur 2507', ruta3_id, false, false, true),
    ('Avenida América Sur, 1315', -8.096000, -79.046000, 'Av. América Sur 1315', ruta3_id, false, false, true),
    ('Avenida César Vallejo, 1361', -8.092000, -79.048000, 'Av. César Vallejo 1361', ruta3_id, false, false, true),
    ('Las Esmeraldas, 532', -8.088000, -79.050000, 'Las Esmeraldas 532', ruta3_id, false, false, true);
END $$;

-- 4. Insertar datos de ejemplo para análisis
INSERT INTO route_requests (origin_lat, origin_lng, destination_name, user_ip, session_id) VALUES
(-8.114722, -79.038611, 'Hospital Regional', '192.168.1.100', 'session_001'),
(-8.112500, -79.035556, 'Terminal El Cortijo', '192.168.1.101', 'session_002');

-- 5. Insertar resultados de ejemplo
DO $$
DECLARE
    req1_id UUID;
    req2_id UUID;
    company1_id UUID;
    company2_id UUID;
BEGIN
    SELECT id INTO req1_id FROM route_requests WHERE destination_name = 'Hospital Regional' LIMIT 1;
    SELECT id INTO req2_id FROM route_requests WHERE destination_name = 'Terminal El Cortijo' LIMIT 1;
    
    SELECT id INTO company1_id FROM transport_companies WHERE route_name LIKE '%(Ida)%' LIMIT 1;
    SELECT id INTO company2_id FROM transport_companies WHERE route_name LIKE '%Óvalo Larco%' LIMIT 1;

    INSERT INTO route_results (request_id, origin_lat, origin_lng, destination_lat, destination_lng, boarding_lat, boarding_lng, distance_km, estimated_time_min, estimated_fare, confidence_score, selected_route_id) VALUES
    (req1_id, -8.114722, -79.038611, -8.115833, -79.039444, -8.115000, -79.035000, 0.85, 25, 2.00, 0.92, (SELECT route_id FROM transport_companies WHERE id = company1_id)),
    (req2_id, -8.112500, -79.035556, -8.128056, -79.042778, -8.112500, -79.035556, 2.30, 35, 2.00, 0.88, (SELECT route_id FROM transport_companies WHERE id = company2_id));
END $$;

-- 6. Insertar estadísticas de ejemplo
INSERT INTO route_analytics (date, total_requests, total_successful_routes, avg_distance_km, avg_estimated_time_min, avg_fare, most_popular_destination, peak_hour, unique_users) VALUES
(CURRENT_DATE, 150, 142, 1.8, 28.5, 1.45, 'Hospital Regional', 8, 120);



---------------------------------------------------------------------------------------------------------------------------------------------------------

-- ============================================
-- INSERCIÓN DE DATOS PARA ETNCASA
-- Empresa de Transporte Nuevo California S.A.
-- Ruta M-10: Grifo El Reposo - Paradero Nuevo California
-- ACTUALIZADO con columna 'active' en bus_stops
-- ============================================

-- 1. Insertar las rutas de transporte de ETNCASA
INSERT INTO transport_routes (name, description, coordinates, distance_km, estimated_duration_min, active) VALUES
(
    'ETNCASA M-10 - Grifo El Reposo → Paradero Nuevo California (Ida)',
    'Ruta M-10 ETNCASA: Grifo El Reposo - Paradero Nuevo California. Cubre 80 paradas principales desde Huanchaco hasta Victor Larco',
    '[
        [-79.089167, -8.079444],
        [-79.075000, -8.095000],
        [-79.060000, -8.105000],
        [-79.045000, -8.110000],
        [-79.030000, -8.112500],
        [-79.018000, -8.115000],
        [-79.005000, -8.118000],
        [-78.995000, -8.120000],
        [-78.985000, -8.122000],
        [-78.975000, -8.124000]
    ]'::jsonb,
    22.5,
    65,
    true
),
(
    'ETNCASA M-10 - Paradero Nuevo California → Grifo El Reposo (Vuelta)',
    'Ruta M-10 ETNCASA (vuelta): Paradero Nuevo California - Grifo El Reposo. Cubre 80 paradas desde Victor Larco hasta Huanchaco',
    '[
        [-78.975000, -8.124000],
        [-78.985000, -8.122000],
        [-78.995000, -8.120000],
        [-79.005000, -8.118000],
        [-79.018000, -8.115000],
        [-79.030000, -8.112500],
        [-79.045000, -8.110000],
        [-79.060000, -8.105000],
        [-79.075000, -8.095000],
        [-79.089167, -8.079444]
    ]'::jsonb,
    22.5,
    65,
    true
);

-- 2. Insertar la empresa de transporte ETNCASA
DO $$
DECLARE
    ruta_ida_id UUID;
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'ETNCASA M-10 - Grifo El Reposo → Paradero Nuevo California (Ida)' LIMIT 1;
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'ETNCASA M-10 - Paradero Nuevo California → Grifo El Reposo (Vuelta)' LIMIT 1;

    INSERT INTO transport_companies (route_id, name, route_name, frequency_min, fare, phone, email, reliability_score, active) VALUES
    (ruta_ida_id, 'Empresa de Transporte Nuevo California S.A. - ETNCASA', 'M-10 Grifo El Reposo - Paradero Nuevo California (Ida)', 10, 2.00, '+51 44 987654', 'informes@etncasa.com.pe', 0.80, true),
    (ruta_vuelta_id, 'Empresa de Transporte Nuevo California S.A. - ETNCASA', 'M-10 Paradero Nuevo California - Grifo El Reposo (Vuelta)', 10, 2.00, '+51 44 987654', 'informes@etncasa.com.pe', 0.80, true);
END $$;

-- 3. Insertar paradas de bus para la ruta de IDA (CON COLUMNA 'active')
DO $$
DECLARE
    ruta_ida_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'ETNCASA M-10 - Grifo El Reposo → Paradero Nuevo California (Ida)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio en Huanchaco
    ('Grifo El Reposo', -8.079444, -79.089167, 'Autopista Panamericana Norte 1330', ruta_ida_id, true, true, true),
    ('Autopista Panamericana Norte 1330', -8.080000, -79.088000, 'Autopista Panamericana Norte 1330', ruta_ida_id, false, false, true),
    ('Avenida Miguel Grau, 573', -8.085000, -79.082000, 'Av. Miguel Grau 573', ruta_ida_id, false, false, true),
    ('Av. Miguel Grau / Manuel Sabogal', -8.087000, -79.080000, 'Av. Miguel Grau con Manuel Sabogal', ruta_ida_id, false, true, true),
    ('Avenida Miguel Grau, 103', -8.089000, -79.078000, 'Av. Miguel Grau 103', ruta_ida_id, false, false, true),
    ('Parada De Bus', -8.091000, -79.076000, 'Parada de Bus Central', ruta_ida_id, false, true, true),
    ('Avenida Miguel Grau, 309', -8.093000, -79.074000, 'Av. Miguel Grau 309', ruta_ida_id, false, false, true),
    ('Avenida Garcilazo De La Vega, 300', -8.095000, -79.072000, 'Av. Garcilazo De La Vega 300', ruta_ida_id, false, false, true),
    ('Avenida Miguel Grau, 600', -8.097000, -79.070000, 'Av. Miguel Grau 600', ruta_ida_id, false, false, true),
    ('Ave. Grau / Ave. Pachacútec', -8.099000, -79.068000, 'Av. Grau con Av. Pachacútec', ruta_ida_id, false, true, true),
    
    -- Zona La Esperanza
    ('Avenida José Gabriel Condorcanqui, 11', -8.101000, -79.066000, 'Av. José Gabriel Condorcanqui 11', ruta_ida_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 104', -8.103000, -79.064000, 'Av. José Gabriel Condorcanqui 104', ruta_ida_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 2585', -8.105000, -79.062000, 'Av. José Gabriel Condorcanqui 2585', ruta_ida_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 2313', -8.107000, -79.060000, 'Av. José Gabriel Condorcanqui 2313', ruta_ida_id, false, false, true),
    ('Jiron El Cairo, 112', -8.109000, -79.058000, 'Jr. El Cairo 112', ruta_ida_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 1923', -8.111000, -79.056000, 'Av. José Gabriel Condorcanqui 1923', ruta_ida_id, false, false, true),
    
    -- Zona Centro - Av. Tahuantinsuyo
    ('Avenida Tahuantinsuyo, 1701', -8.113000, -79.054000, 'Av. Tahuantinsuyo 1701', ruta_ida_id, false, true, true),
    ('Avenida Tahuantinsuyo, 1505', -8.114000, -79.052000, 'Av. Tahuantinsuyo 1505', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1318', -8.115000, -79.050000, 'Av. Tahuantinsuyo 1318', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1111', -8.116000, -79.048000, 'Av. Tahuantinsuyo 1111', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 915', -8.117000, -79.046000, 'Av. Tahuantinsuyo 915', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 675', -8.118000, -79.044000, 'Av. Tahuantinsuyo 675', ruta_ida_id, false, false, true),
    
    -- Zona Av. Túpac Amaru
    ('Avenida Túpac Amaru, 1605', -8.119000, -79.042000, 'Av. Túpac Amaru 1605', ruta_ida_id, false, true, true),
    ('Avenida Túpac Amaru, 1409', -8.120000, -79.040000, 'Av. Túpac Amaru 1409', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 1351', -8.121000, -79.038000, 'Av. Túpac Amaru 1351', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 1109', -8.122000, -79.036000, 'Av. Túpac Amaru 1109', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 985', -8.123000, -79.034000, 'Av. Túpac Amaru 985', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 835', -8.124000, -79.032000, 'Av. Túpac Amaru 835', ruta_ida_id, false, false, true),
    
    -- Zona Av. América Norte/Sur
    ('Avenida América Norte, 1765', -8.108000, -79.030000, 'Av. América Norte 1765', ruta_ida_id, false, true, true),
    ('Avenida América Norte, 1379', -8.109000, -79.028000, 'Av. América Norte 1379', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 1125', -8.110000, -79.026000, 'Av. América Norte 1125', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 901', -8.111000, -79.024000, 'Av. América Norte 901', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 527', -8.112500, -79.022000, 'Av. América Norte 527', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 217', -8.113500, -79.020000, 'Av. América Norte 217', ruta_ida_id, false, true, true),
    
    -- Cruce América Norte/Sur
    ('Avenida América Sur, 244', -8.115000, -79.018000, 'Av. América Sur 244', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 348', -8.116000, -79.016000, 'Av. América Sur 348', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 490', -8.117000, -79.014000, 'Av. América Sur 490', ruta_ida_id, false, true, true),
    ('Guzmán Barrón, 387', -8.118000, -79.012000, 'Guzmán Barrón 387', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 898', -8.119000, -79.010000, 'Av. América Sur 898', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1102', -8.120000, -79.008000, 'Av. América Sur 1102', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1280', -8.121000, -79.006000, 'Av. América Sur 1280', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1386', -8.122000, -79.004000, 'Av. América Sur 1386', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1610', -8.123000, -79.002000, 'Av. América Sur 1610', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1986', -8.124000, -79.000000, 'Av. América Sur 1986', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2156', -8.125000, -78.998000, 'Av. América Sur 2156', ruta_ida_id, false, true, true),
    ('Avenida América Sur, 2368', -8.126000, -78.996000, 'Av. América Sur 2368', ruta_ida_id, false, false, true),
    ('Avenida Moche, 999', -8.127000, -78.994000, 'Av. Moche 999', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2490', -8.128000, -78.992000, 'Av. América Sur 2490', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2634', -8.129000, -78.990000, 'Av. América Sur 2634', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2860', -8.130000, -78.988000, 'Av. América Sur 2860', ruta_ida_id, false, false, true),
    ('Bulgaria, 124', -8.131000, -78.986000, 'Bulgaria 124', ruta_ida_id, false, false, true),
    ('Republica Dominicana, 15', -8.132000, -78.984000, 'Republica Dominicana 15', ruta_ida_id, false, false, true),
    
    -- Zona Victor Larco
    ('Avenida América Sur, 3704', -8.133000, -78.982000, 'Av. América Sur 3704', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3925', -8.134000, -78.980000, 'Av. América Sur 3925', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1196', -8.135000, -78.978000, 'Av. Larco 1196', ruta_ida_id, false, true, true),
    ('La Libertad 773, 1290', -8.136000, -78.976000, 'La Libertad 773, 1290', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1680', -8.137000, -78.974000, 'Av. Larco 1680', ruta_ida_id, false, false, true),
    ('La Libertad 773, 1884', -8.138000, -78.972000, 'La Libertad 773, 1884', ruta_ida_id, false, false, true),
    ('Avenida Larco, 2179', -8.139000, -78.970000, 'Av. Larco 2179', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1205', -8.140000, -78.968000, 'Av. Larco 1205', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1017', -8.141000, -78.966000, 'Av. Larco 1017', ruta_ida_id, false, false, true),
    ('Avenida Larco, 904', -8.142000, -78.964000, 'Av. Larco 904', ruta_ida_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 627', -8.143000, -78.962000, 'Av. Víctor Larco Herrera 627', ruta_ida_id, false, true, true),
    ('Avenida Víctor Larco Herrera, 417', -8.144000, -78.960000, 'Av. Víctor Larco Herrera 417', ruta_ida_id, false, false, true),
    
    -- Final en Victor Larco
    ('Los Desamparados, 196', -8.145000, -78.958000, 'Los Desamparados 196', ruta_ida_id, false, false, true),
    ('Los Desamparados, 250', -8.146000, -78.956000, 'Los Desamparados 250', ruta_ida_id, false, false, true),
    ('Los Desamparados, 380', -8.147000, -78.954000, 'Los Desamparados 380', ruta_ida_id, false, false, true),
    ('Los Desamparados, 449', -8.148000, -78.952000, 'Los Desamparados 449', ruta_ida_id, false, false, true),
    ('Los Desamparados, 556', -8.149000, -78.950000, 'Los Desamparados 556', ruta_ida_id, false, false, true),
    ('Avenida Libertad, 395', -8.150000, -78.948000, 'Av. Libertad 395', ruta_ida_id, false, true, true),
    ('Paradero Nuevo California', -8.124000, -78.975000, 'Bolivia 620 - Terminal Final', ruta_ida_id, true, true, true);
END $$;

-- 4. Insertar paradas de bus para la ruta de VUELTA (CON COLUMNA 'active')
DO $$
DECLARE
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'ETNCASA M-10 - Paradero Nuevo California → Grifo El Reposo (Vuelta)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    ('Bolivia, 620', -8.124000, -78.975000, 'Bolivia 620 - Terminal Inicio', ruta_vuelta_id, true, true, true),
    ('Avenida Libertad, 373', -8.150000, -78.948000, 'Av. Libertad 373', ruta_vuelta_id, false, true, true),
    ('Los Desamparados, 3', -8.149000, -78.950000, 'Los Desamparados 3', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 405', -8.147000, -78.954000, 'Los Desamparados 405', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 329a', -8.146000, -78.956000, 'Los Desamparados 329a', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 209', -8.145000, -78.958000, 'Los Desamparados 209', ruta_vuelta_id, false, false, true),
    
    -- Victor Larco (vuelta)
    ('Avenida Víctor Larco Herrera, 384', -8.144000, -78.960000, 'Av. Víctor Larco Herrera 384', ruta_vuelta_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 580', -8.143000, -78.962000, 'Av. Víctor Larco Herrera 580', ruta_vuelta_id, false, true, true),
    ('Avenida Víctor Larco Herrera, 878', -8.142000, -78.964000, 'Av. Víctor Larco Herrera 878', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 994', -8.141000, -78.966000, 'Av. Larco 994', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1170', -8.140000, -78.968000, 'Av. Larco 1170', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1290', -8.139000, -78.970000, 'Av. Larco 1290', ruta_vuelta_id, false, false, true),
    
    -- Av. América Sur (vuelta)
    ('Avenida América Sur, 3959', -8.134000, -78.980000, 'Av. América Sur 3959', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3811', -8.133000, -78.982000, 'Av. América Sur 3811', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3500', -8.132000, -78.984000, 'Av. América Sur 3500', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3145', -8.131000, -78.986000, 'Av. América Sur 3145', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2847', -8.130000, -78.988000, 'Av. América Sur 2847', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2709', -8.129000, -78.990000, 'Av. América Sur 2709', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2507', -8.128000, -78.992000, 'Av. América Sur 2507', ruta_vuelta_id, false, true, true),
    ('Avenida América Sur, 2415', -8.127000, -78.994000, 'Av. América Sur 2415', ruta_vuelta_id, false, false, true),
    ('Manco Inca, 112', -8.126000, -78.996000, 'Manco Inca 112', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2169', -8.125000, -78.998000, 'Av. América Sur 2169', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2009', -8.124000, -79.000000, 'Av. América Sur 2009', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1753', -8.123000, -79.002000, 'Av. América Sur 1753', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1459', -8.122000, -79.004000, 'Av. América Sur 1459', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1315', -8.121000, -79.006000, 'Av. América Sur 1315', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1125', -8.120000, -79.008000, 'Av. América Sur 1125', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 921', -8.119000, -79.010000, 'Av. América Sur 921', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 735', -8.118000, -79.012000, 'Av. América Sur 735', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 483', -8.117000, -79.014000, 'Av. América Sur 483', ruta_vuelta_id, false, true, true),
    ('Avenida América Sur, 447', -8.116000, -79.016000, 'Av. América Sur 447', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 283', -8.115000, -79.018000, 'Av. América Sur 283', ruta_vuelta_id, false, false, true),
    
    -- Av. América Norte (vuelta)
    ('Avenida América Norte, 164', -8.113500, -79.020000, 'Av. América Norte 164', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 460', -8.112500, -79.022000, 'Av. América Norte 460', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 682', -8.111000, -79.024000, 'Av. América Norte 682', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 879', -8.110000, -79.026000, 'Av. América Norte 879', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 1076', -8.109000, -79.028000, 'Av. América Norte 1076', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 1335', -8.108000, -79.030000, 'Av. América Norte 1335', ruta_vuelta_id, false, true, true),
    ('Avenida América Norte, 1698', -8.107000, -79.032000, 'Av. América Norte 1698', ruta_vuelta_id, false, false, true),
    
    -- Av. Túpac Amaru (vuelta)
    ('Avenida Túpac Amaru, 802', -8.124000, -79.032000, 'Av. Túpac Amaru 802', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 916', -8.123000, -79.034000, 'Av. Túpac Amaru 916', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1002', -8.122000, -79.036000, 'Av. Túpac Amaru 1002', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1230', -8.121000, -79.038000, 'Av. Túpac Amaru 1230', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1302', -8.120000, -79.040000, 'Av. Túpac Amaru 1302', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1520', -8.119000, -79.042000, 'Av. Túpac Amaru 1520', ruta_vuelta_id, false, true, true),
    ('Avenida Túpac Amaru, 1750', -8.118000, -79.044000, 'Av. Túpac Amaru 1750', ruta_vuelta_id, false, false, true),
    
    -- Av. Tahuantinsuyo (vuelta)
    ('Avenida Tahuantinsuyo, 874', -8.117000, -79.046000, 'Av. Tahuantinsuyo 874', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1080', -8.116000, -79.048000, 'Av. Tahuantinsuyo 1080', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1280', -8.115000, -79.050000, 'Av. Tahuantinsuyo 1280', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1478', -8.114000, -79.052000, 'Av. Tahuantinsuyo 1478', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1688', -8.113000, -79.054000, 'Av. Tahuantinsuyo 1688', ruta_vuelta_id, false, true, true),
    ('Avenida Tahuantinsuyo, 1882', -8.112000, -79.056000, 'Av. Tahuantinsuyo 1882', ruta_vuelta_id, false, false, true),
    
    -- La Esperanza (vuelta)
    ('Avenida José Gabriel Condorcanqui, 2056', -8.111000, -79.056000, 'Av. José Gabriel Condorcanqui 2056', ruta_vuelta_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 2290', -8.109000, -79.058000, 'Av. José Gabriel Condorcanqui 2290', ruta_vuelta_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 2492', -8.107000, -79.060000, 'Av. José Gabriel Condorcanqui 2492', ruta_vuelta_id, false, false, true),
    ('Avenida Indo America, 107', -8.105000, -79.062000, 'Av. Indo America 107', ruta_vuelta_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 133', -8.103000, -79.064000, 'Av. José Gabriel Condorcanqui 133', ruta_vuelta_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 11', -8.101000, -79.066000, 'Av. José Gabriel Condorcanqui 11', ruta_vuelta_id, false, false, true),
    
    -- Huanchaco (final vuelta)
    ('Ave. Grau / Ave. Hidrandina', -8.099000, -79.068000, 'Av. Grau con Av. Hidrandina', ruta_vuelta_id, false, true, true),
    ('Ave. Grau / Ave. Pachacútec', -8.097000, -79.070000, 'Av. Grau con Av. Pachacútec', ruta_vuelta_id, false, false, true),
    ('Avenida Miguel Grau, 600', -8.095000, -79.072000, 'Av. Miguel Grau 600', ruta_vuelta_id, false, false, true),
    ('Avenida Garcilazo De La Vega, 180', -8.093000, -79.074000, 'Av. Garcilazo De La Vega 180', ruta_vuelta_id, false, false, true),
    ('Avenida Miguel Grau, 309', -8.091000, -79.076000, 'Av. Miguel Grau 309', ruta_vuelta_id, false, false, true),
    ('Parada De Bus', -8.089000, -79.078000, 'Parada de Bus Central', ruta_vuelta_id, false, true, true),
    ('Avenida Miguel Grau, 103', -8.087000, -79.080000, 'Av. Miguel Grau 103', ruta_vuelta_id, false, false, true),
    ('Avenida Miguel Grau, 573', -8.085000, -79.082000, 'Av. Miguel Grau 573', ruta_vuelta_id, false, false, true),
    ('Autopista Panamericana Norte 760', -8.082000, -79.086000, 'Autopista Panamericana Norte 760', ruta_vuelta_id, false, false, true),
    ('Autopista Panamericana Norte, 380', -8.079444, -79.089167, 'Autopista Panamericana Norte 380 - Terminal Final', ruta_vuelta_id, true, true, true);
END $$;


---------------------------------------------------------------------------------------------------------------------------------------------------------------

-- ============================================
-- INSERCIÓN DE DATOS PARA ETNCASA - RUTA M-11
-- Empresa de Transporte Nuevo California S.A.
-- Ruta M-11: Nuevo Trujillo - Paradero Nuevo California
-- Tarifa: S/ 2.00
-- ACTUALIZADO con columna 'active' en bus_stops
-- ============================================

-- 1. Insertar las rutas de transporte M-11
INSERT INTO transport_routes (name, description, coordinates, distance_km, estimated_duration_min, active) VALUES
(
    'ETNCASA M-11 - Nuevo Trujillo → Paradero Nuevo California (Ida)',
    'Ruta M-11 ETNCASA: Nuevo Trujillo - Paradero Nuevo California. Cubre 82 paradas desde Huanchaco hasta Victor Larco. Línea más larga de ETNCASA con 28 km',
    '[
        [-79.123456, -8.065000],
        [-79.110000, -8.075000],
        [-79.095000, -8.085000],
        [-79.080000, -8.095000],
        [-79.065000, -8.105000],
        [-79.050000, -8.110000],
        [-79.035000, -8.112500],
        [-79.020000, -8.115000],
        [-79.005000, -8.118000],
        [-78.990000, -8.120000],
        [-78.975000, -8.124000]
    ]'::jsonb,
    28.0,
    75,
    true
),
(
    'ETNCASA M-11 - Paradero Nuevo California → Nuevo Trujillo (Vuelta)',
    'Ruta M-11 ETNCASA (vuelta): Paradero Nuevo California - Nuevo Trujillo. Cubre 73 paradas desde Victor Larco hasta Huanchaco',
    '[
        [-78.975000, -8.124000],
        [-78.990000, -8.120000],
        [-79.005000, -8.118000],
        [-79.020000, -8.115000],
        [-79.035000, -8.112500],
        [-79.050000, -8.110000],
        [-79.065000, -8.105000],
        [-79.080000, -8.095000],
        [-79.095000, -8.085000],
        [-79.110000, -8.075000],
        [-79.123456, -8.065000]
    ]'::jsonb,
    28.0,
    75,
    true
);

-- 2. Insertar la empresa de transporte ETNCASA para M-11
DO $$
DECLARE
    ruta_ida_id UUID;
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'ETNCASA M-11 - Nuevo Trujillo → Paradero Nuevo California (Ida)' LIMIT 1;
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'ETNCASA M-11 - Paradero Nuevo California → Nuevo Trujillo (Vuelta)' LIMIT 1;

    INSERT INTO transport_companies (route_id, name, route_name, frequency_min, fare, phone, email, reliability_score, active) VALUES
    (ruta_ida_id, 'Empresa de Transporte Nuevo California S.A. - ETNCASA', 'M-11 Nuevo Trujillo - Paradero Nuevo California (Ida)', 12, 2.00, '+51 44 987654', 'informes@etncasa.com.pe', 0.82, true),
    (ruta_vuelta_id, 'Empresa de Transporte Nuevo California S.A. - ETNCASA', 'M-11 Paradero Nuevo California - Nuevo Trujillo (Vuelta)', 12, 2.00, '+51 44 987654', 'informes@etncasa.com.pe', 0.82, true);
END $$;

-- 3. Insertar paradas de bus para la ruta M-11 IDA (82 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_ida_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'ETNCASA M-11 - Nuevo Trujillo → Paradero Nuevo California (Ida)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio en Huanchaco (Nuevo Trujillo)
    ('Avenida Los Sauces', -8.065000, -79.123456, 'Av. Los Sauces - Inicio Nuevo Trujillo', ruta_ida_id, true, true, true),
    ('Las Magnolias/Los Alisos', -8.067000, -79.121000, 'Las Magnolias con Los Alisos', ruta_ida_id, false, false, true),
    ('Las Magnolias/ Manco Kapak', -8.069000, -79.119000, 'Las Magnolias con Manco Kapak', ruta_ida_id, false, false, true),
    ('Las Magnolias/Atahualpa', -8.071000, -79.117000, 'Las Magnolias con Atahualpa', ruta_ida_id, false, false, true),
    ('Las Magnolias 838', -8.073000, -79.115000, 'Las Magnolias 838', ruta_ida_id, false, false, true),
    ('Las Magnolias/Av. Pisaac', -8.075000, -79.113000, 'Las Magnolias con Av. Pisaac', ruta_ida_id, false, true, true),
    ('Ave. Pisaac / Calle Pachacutec', -8.077000, -79.111000, 'Av. Pisaac con Calle Pachacutec', ruta_ida_id, false, false, true),
    ('Cajabamba, 1703', -8.079000, -79.109000, 'Cajabamba 1703', ruta_ida_id, false, false, true),
    ('Calle Cajabamba / Calle Huiracocha', -8.081000, -79.107000, 'Calle Cajabamba con Calle Huiracocha', ruta_ida_id, false, false, true),
    ('Calle Cajabamba / Ave. Nuevo Trujillo', -8.083000, -79.105000, 'Calle Cajabamba con Av. Nuevo Trujillo', ruta_ida_id, false, true, true),
    ('Parada De Bus', -8.085000, -79.103000, 'Parada de Bus Nuevo Trujillo', ruta_ida_id, false, true, true),
    
    -- Zona Mansiche
    ('Ave. Cardenales / Ave. Fujimori', -8.087000, -79.101000, 'Av. Cardenales con Av. Fujimori', ruta_ida_id, false, false, true),
    ('Ave. Cardenales / Ave. Industrial', -8.089000, -79.099000, 'Av. Cardenales con Av. Industrial', ruta_ida_id, false, false, true),
    ('Ave. Cardenales / Ave. F', -8.091000, -79.097000, 'Av. Cardenales con Av. F', ruta_ida_id, false, false, true),
    ('Ave. Cardenales / Ave. G', -8.093000, -79.095000, 'Av. Cardenales con Av. G', ruta_ida_id, false, false, true),
    ('Mansiche, B19', -8.095000, -79.093000, 'Mansiche B19', ruta_ida_id, false, false, true),
    ('Calle 9 / Ave. Cahuide', -8.097000, -79.091000, 'Calle 9 con Av. Cahuide', ruta_ida_id, false, false, true),
    ('Cahuide, 32', -8.099000, -79.089000, 'Cahuide 32', ruta_ida_id, false, false, true),
    
    -- Zona Egipto/Chancay
    ('Egipto, 1019', -8.101000, -79.087000, 'Egipto 1019', ruta_ida_id, false, false, true),
    ('Egipto, 849', -8.103000, -79.085000, 'Egipto 849', ruta_ida_id, false, false, true),
    ('Chancay, 969', -8.105000, -79.083000, 'Chancay 969', ruta_ida_id, false, false, true),
    ('Chancay, 712', -8.106000, -79.081000, 'Chancay 712', ruta_ida_id, false, false, true),
    ('Chancay, 527', -8.107000, -79.079000, 'Chancay 527', ruta_ida_id, false, false, true),
    ('Chancay, 311', -8.108000, -79.077000, 'Chancay 311', ruta_ida_id, false, false, true),
    ('Mateo Del Toro Y Zambrano, 669', -8.109000, -79.075000, 'Mateo Del Toro Y Zambrano 669', ruta_ida_id, false, false, true),
    ('Guadalupe Victoria, 331', -8.110000, -79.073000, 'Guadalupe Victoria 331', ruta_ida_id, false, false, true),
    ('Ayacucho, 173', -8.111000, -79.071000, 'Ayacucho 173', ruta_ida_id, false, false, true),
    ('Carabobo, 100', -8.112000, -79.069000, 'Carabobo 100', ruta_ida_id, false, true, true),
    
    -- Zona La Esperanza (Av. Nicolás De Piérola)
    ('Avenida Nicolás De Piérola, 1840', -8.113000, -79.067000, 'Av. Nicolás De Piérola 1840', ruta_ida_id, false, false, true),
    ('Avenida Nicolás De Piérola, 1845', -8.114000, -79.065000, 'Av. Nicolás De Piérola 1845', ruta_ida_id, false, false, true),
    ('Avenida Metropolitana I, 1565', -8.115000, -79.063000, 'Av. Metropolitana I 1565', ruta_ida_id, false, false, true),
    ('Avenida Nicolás De Piérola, 1414', -8.116000, -79.061000, 'Av. Nicolás De Piérola 1414', ruta_ida_id, false, false, true),
    ('Avenida Pablo Casals, 298', -8.117000, -79.059000, 'Av. Pablo Casals 298', ruta_ida_id, false, false, true),
    ('Avenida Pablo Casals, 392', -8.118000, -79.057000, 'Av. Pablo Casals 392', ruta_ida_id, false, true, true),
    
    -- Zona Av. Túpac Amaru (compartida con M-10)
    ('Avenida Túpac Amaru, 1351', -8.121000, -79.038000, 'Av. Túpac Amaru 1351', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 1109', -8.122000, -79.036000, 'Av. Túpac Amaru 1109', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 985', -8.123000, -79.034000, 'Av. Túpac Amaru 985', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 835', -8.124000, -79.032000, 'Av. Túpac Amaru 835', ruta_ida_id, false, false, true),
    
    -- Zona Av. América Norte/Sur
    ('Avenida América Norte, 1765', -8.108000, -79.030000, 'Av. América Norte 1765', ruta_ida_id, false, true, true),
    ('Avenida América Norte, 1379', -8.109000, -79.028000, 'Av. América Norte 1379', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 1125', -8.110000, -79.026000, 'Av. América Norte 1125', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 901', -8.111000, -79.024000, 'Av. América Norte 901', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 789', -8.111500, -79.023000, 'Av. América Norte 789', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 527', -8.112500, -79.022000, 'Av. América Norte 527', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 217', -8.113500, -79.020000, 'Av. América Norte 217', ruta_ida_id, false, true, true),
    ('Avenida América Sur, 244', -8.115000, -79.018000, 'Av. América Sur 244', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 348', -8.116000, -79.016000, 'Av. América Sur 348', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 490', -8.117000, -79.014000, 'Av. América Sur 490', ruta_ida_id, false, true, true),
    ('Guzmán Barrón, 387', -8.118000, -79.012000, 'Guzmán Barrón 387', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 898', -8.119000, -79.010000, 'Av. América Sur 898', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1102', -8.120000, -79.008000, 'Av. América Sur 1102', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1280', -8.121000, -79.006000, 'Av. América Sur 1280', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1386', -8.122000, -79.004000, 'Av. América Sur 1386', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1610', -8.123000, -79.002000, 'Av. América Sur 1610', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1986', -8.124000, -79.000000, 'Av. América Sur 1986', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2156', -8.125000, -78.998000, 'Av. América Sur 2156', ruta_ida_id, false, true, true),
    ('Avenida América Sur, 2368', -8.126000, -78.996000, 'Av. América Sur 2368', ruta_ida_id, false, false, true),
    ('Avenida Moche, 999', -8.127000, -78.994000, 'Av. Moche 999', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2490', -8.128000, -78.992000, 'Av. América Sur 2490', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2634', -8.129000, -78.990000, 'Av. América Sur 2634', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2860', -8.130000, -78.988000, 'Av. América Sur 2860', ruta_ida_id, false, false, true),
    ('Bulgaria, 124', -8.131000, -78.986000, 'Bulgaria 124', ruta_ida_id, false, false, true),
    ('Republica Dominicana, 15', -8.132000, -78.984000, 'Republica Dominicana 15', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 917', -8.132500, -78.983000, 'Av. América Sur 917', ruta_ida_id, false, false, true),
    
    -- Zona Victor Larco
    ('Avenida América Sur, 3704', -8.133000, -78.982000, 'Av. América Sur 3704', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3925', -8.134000, -78.980000, 'Av. América Sur 3925', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1196', -8.135000, -78.978000, 'Av. Larco 1196', ruta_ida_id, false, true, true),
    ('La Libertad 773, 1290', -8.136000, -78.976000, 'La Libertad 773, 1290', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1680', -8.137000, -78.974000, 'Av. Larco 1680', ruta_ida_id, false, false, true),
    ('La Libertad 773, 1884', -8.138000, -78.972000, 'La Libertad 773, 1884', ruta_ida_id, false, false, true),
    ('Avenida Larco, 2179', -8.139000, -78.970000, 'Av. Larco 2179', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1205', -8.140000, -78.968000, 'Av. Larco 1205', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1017', -8.141000, -78.966000, 'Av. Larco 1017', ruta_ida_id, false, false, true),
    ('Avenida Larco, 904', -8.142000, -78.964000, 'Av. Larco 904', ruta_ida_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 627', -8.143000, -78.962000, 'Av. Víctor Larco Herrera 627', ruta_ida_id, false, true, true),
    ('Avenida Víctor Larco Herrera, 417', -8.144000, -78.960000, 'Av. Víctor Larco Herrera 417', ruta_ida_id, false, false, true),
    ('Los Desamparados, 196', -8.145000, -78.958000, 'Los Desamparados 196', ruta_ida_id, false, false, true),
    ('Los Desamparados, 250', -8.146000, -78.956000, 'Los Desamparados 250', ruta_ida_id, false, false, true),
    ('Los Desamparados, 380', -8.147000, -78.954000, 'Los Desamparados 380', ruta_ida_id, false, false, true),
    ('Los Desamparados, 449', -8.148000, -78.952000, 'Los Desamparados 449', ruta_ida_id, false, false, true),
    ('Los Desamparados, 556', -8.149000, -78.950000, 'Los Desamparados 556', ruta_ida_id, false, false, true),
    ('Avenida Libertad, 395', -8.150000, -78.948000, 'Av. Libertad 395', ruta_ida_id, false, true, true),
    
    -- Terminal Final
    ('Paradero Nuevo California', -8.124000, -78.975000, 'Bolivia 620 - Terminal Final', ruta_ida_id, true, true, true);
END $$;

-- 4. Insertar paradas de bus para la ruta M-11 VUELTA (73 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'ETNCASA M-11 - Paradero Nuevo California → Nuevo Trujillo (Vuelta)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio en Victor Larco
    ('Bolivia, 620', -8.124000, -78.975000, 'Bolivia 620 - Terminal Inicio', ruta_vuelta_id, true, true, true),
    ('Avenida Libertad, 373', -8.150000, -78.948000, 'Av. Libertad 373', ruta_vuelta_id, false, true, true),
    ('Los Desamparados, 3', -8.149000, -78.950000, 'Los Desamparados 3', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 405', -8.147000, -78.954000, 'Los Desamparados 405', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 329a', -8.146000, -78.956000, 'Los Desamparados 329a', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 209', -8.145000, -78.958000, 'Los Desamparados 209', ruta_vuelta_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 384', -8.144000, -78.960000, 'Av. Víctor Larco Herrera 384', ruta_vuelta_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 580', -8.143000, -78.962000, 'Av. Víctor Larco Herrera 580', ruta_vuelta_id, false, true, true),
    ('Avenida Víctor Larco Herrera, 878', -8.142000, -78.964000, 'Av. Víctor Larco Herrera 878', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 994', -8.141000, -78.966000, 'Av. Larco 994', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1170', -8.140000, -78.968000, 'Av. Larco 1170', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1290', -8.139000, -78.970000, 'Av. Larco 1290', ruta_vuelta_id, false, false, true),
    ('Av. Víctor Raúl Haya De La Torre / Av. Víctor Larco', -8.138500, -78.971000, 'Av. Víctor Raúl Haya De La Torre con Av. Víctor Larco', ruta_vuelta_id, false, true, true),
    ('Avenida Larco, 1715', -8.137000, -78.974000, 'Av. Larco 1715', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1514', -8.136500, -78.975000, 'Av. Larco 1514', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1229', -8.136000, -78.976000, 'Av. Larco 1229', ruta_vuelta_id, false, false, true),
    
    -- Av. América Sur (vuelta)
    ('Avenida América Sur, 3959', -8.134000, -78.980000, 'Av. América Sur 3959', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3811', -8.133000, -78.982000, 'Av. América Sur 3811', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3500', -8.132000, -78.984000, 'Av. América Sur 3500', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3145', -8.131000, -78.986000, 'Av. América Sur 3145', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3134', -8.130500, -78.987000, 'Av. América Sur 3134', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2847', -8.130000, -78.988000, 'Av. América Sur 2847', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2709', -8.129000, -78.990000, 'Av. América Sur 2709', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2507', -8.128000, -78.992000, 'Av. América Sur 2507', ruta_vuelta_id, false, true, true),
    ('Avenida América Sur, 2415', -8.127000, -78.994000, 'Av. América Sur 2415', ruta_vuelta_id, false, false, true),
    ('Manco Inca, 112', -8.126000, -78.996000, 'Manco Inca 112', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2169', -8.125000, -78.998000, 'Av. América Sur 2169', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2009', -8.124000, -79.000000, 'Av. América Sur 2009', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1753', -8.123000, -79.002000, 'Av. América Sur 1753', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1459', -8.122000, -79.004000, 'Av. América Sur 1459', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1315', -8.121000, -79.006000, 'Av. América Sur 1315', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1125', -8.120000, -79.008000, 'Av. América Sur 1125', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 921', -8.119000, -79.010000, 'Av. América Sur 921', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 735', -8.118000, -79.012000, 'Av. América Sur 735', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 483', -8.117000, -79.014000, 'Av. América Sur 483', ruta_vuelta_id, false, true, true),
    ('Avenida América Sur, 447', -8.116000, -79.016000, 'Av. América Sur 447', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 283', -8.115000, -79.018000, 'Av. América Sur 283', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 164', -8.113500, -79.020000, 'Av. América Norte 164', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 460', -8.112500, -79.022000, 'Av. América Norte 460', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 682', -8.111000, -79.024000, 'Av. América Norte 682', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 879', -8.110000, -79.026000, 'Av. América Norte 879', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 1076', -8.109000, -79.028000, 'Av. América Norte 1076', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 1335', -8.108000, -79.030000, 'Av. América Norte 1335', ruta_vuelta_id, false, true, true),
    ('Avenida América Norte, 1698', -8.107000, -79.032000, 'Av. América Norte 1698', ruta_vuelta_id, false, false, true),
    
    -- Av. Túpac Amaru (vuelta)
    ('Avenida Túpac Amaru, 802', -8.124000, -79.032000, 'Av. Túpac Amaru 802', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 916', -8.123000, -79.034000, 'Av. Túpac Amaru 916', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1002', -8.122000, -79.036000, 'Av. Túpac Amaru 1002', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1230', -8.121000, -79.038000, 'Av. Túpac Amaru 1230', ruta_vuelta_id, false, false, true),
    
    -- Zona Pablo Casals (La Esperanza)
    ('Avenida Pablo Casals, 457', -8.118000, -79.057000, 'Av. Pablo Casals 457', ruta_vuelta_id, false, false, true),
    ('Avenida Pablo Casals, 305', -8.117500, -79.058000, 'Av. Pablo Casals 305', ruta_vuelta_id, false, false, true),
    ('Avenida Pablo Casals, 119', -8.117000, -79.059000, 'Av. Pablo Casals 119', ruta_vuelta_id, false, true, true),
    ('Avenida Indoamerica, 3266', -8.116000, -79.061000, 'Av. Indoamerica 3266', ruta_vuelta_id, false, false, true),
    ('Avenida Nicolás De Piérola, 1800', -8.115000, -79.063000, 'Av. Nicolás De Piérola 1800', ruta_vuelta_id, false, false, true),
    ('Avenida Nicolás De Piérola, 1836', -8.114000, -79.065000, 'Av. Nicolás De Piérola 1836', ruta_vuelta_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 1084', -8.113000, -79.067000, 'Av. José Gabriel Condorcanqui 1084', ruta_vuelta_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 1226', -8.112000, -79.069000, 'Av. José Gabriel Condorcanqui 1226', ruta_vuelta_id, false, false, true),
    ('Guadalupe Victoria, 264', -8.111000, -79.071000, 'Guadalupe Victoria 264', ruta_vuelta_id, false, false, true),
    ('Mateo Del Toro Y Zambrano 508', -8.110000, -79.073000, 'Mateo Del Toro Y Zambrano 508', ruta_vuelta_id, false, false, true),
    
    -- Zona Chancay/Egipto (vuelta)
    ('Galan, 1556', -8.109000, -79.075000, 'Galan 1556', ruta_vuelta_id, false, false, true),
    ('Calle Jose Antonio Galan, 1746', -8.108500, -79.076000, 'Calle Jose Antonio Galan 1746', ruta_vuelta_id, false, false, true),
    ('Chancay, 678', -8.108000, -79.077000, 'Chancay 678', ruta_vuelta_id, false, false, true),
    ('Chancay, 974', -8.106000, -79.081000, 'Chancay 974', ruta_vuelta_id, false, false, true),
    ('Egipto, 860', -8.104000, -79.084000, 'Egipto 860', ruta_vuelta_id, false, false, true),
    ('Egipto, 996', -8.102000, -79.086000, 'Egipto 996', ruta_vuelta_id, false, false, true),
    ('Egipto, 1174', -8.100000, -79.088000, 'Egipto 1174', ruta_vuelta_id, false, false, true),
    
    -- Zona Mansiche (vuelta)
    ('Ave. Cahuide / Calle 9', -8.098000, -79.090000, 'Av. Cahuide con Calle 9', ruta_vuelta_id, false, false, true),
    ('Mansiche, B19', -8.096000, -79.092000, 'Mansiche B19', ruta_vuelta_id, false, false, true),
    ('Calle 9 / Ave. G', -8.094000, -79.094000, 'Calle 9 con Av. G', ruta_vuelta_id, false, false, true),
    ('Ave. Cardenales / Ave. F', -8.092000, -79.096000, 'Av. Cardenales con Av. F', ruta_vuelta_id, false, false, true),
    ('Ave. Cardenales / Ave. Industrial', -8.090000, -79.098000, 'Av. Cardenales con Av. Industrial', ruta_vuelta_id, false, false, true),
    ('Ave. Cardenales / Ave. Fujimori', -8.088000, -79.100000, 'Av. Cardenales con Av. Fujimori', ruta_vuelta_id, false, false, true),
    ('Parada De Bus', -8.086000, -79.102000, 'Parada de Bus Nuevo Trujillo', ruta_vuelta_id, false, true, true),
    
    -- Terminal Final Huanchaco
    ('Av. Nuevo Trujillo/Av. San Pedro', -8.065000, -79.123456, 'Av. Nuevo Trujillo con Av. San Pedro - Terminal Final', ruta_vuelta_id, true, true, true);
END $$;


------------------------------------------------------------------------------------------------------------------------------------------------------------

-- ============================================
-- INSERCIÓN DE DATOS PARA ETNCASA - RUTA M-09
-- Empresa de Transporte Nuevo California S.A.
-- Ruta M-09: Paradero Nuevo California - Nuevo Trujillo
-- Tarifa: S/ 2.00
-- Línea más corta de ETNCASA (18 km, 73 paradas)
-- ACTUALIZADO con columna 'active' en bus_stops
-- ============================================

-- 1. Insertar las rutas de transporte M-09
INSERT INTO transport_routes (name, description, coordinates, distance_km, estimated_duration_min, active) VALUES
(
    'ETNCASA M-09 - Paradero Nuevo California → Nuevo Trujillo (Ida)',
    'Ruta M-09 ETNCASA: Paradero Nuevo California - Nuevo Trujillo. Línea más corta de ETNCASA con 18 km y 72 paradas desde Victor Larco hasta Huanchaco',
    '[
        [-78.975000, -8.124000],
        [-78.990000, -8.120000],
        [-79.005000, -8.118000],
        [-79.020000, -8.115000],
        [-79.035000, -8.112500],
        [-79.050000, -8.110000],
        [-79.065000, -8.105000],
        [-79.080000, -8.095000],
        [-79.095000, -8.085000],
        [-79.110000, -8.075000],
        [-79.123456, -8.065000]
    ]'::jsonb,
    18.0,
    50,
    true
),
(
    'ETNCASA M-09 - Nuevo Trujillo → Paradero Nuevo California (Vuelta)',
    'Ruta M-09 ETNCASA (vuelta): Nuevo Trujillo - Paradero Nuevo California. Cubre 81 paradas desde Huanchaco hasta Victor Larco',
    '[
        [-79.123456, -8.065000],
        [-79.110000, -8.075000],
        [-79.095000, -8.085000],
        [-79.080000, -8.095000],
        [-79.065000, -8.105000],
        [-79.050000, -8.110000],
        [-79.035000, -8.112500],
        [-79.020000, -8.115000],
        [-79.005000, -8.118000],
        [-78.990000, -8.120000],
        [-78.975000, -8.124000]
    ]'::jsonb,
    18.0,
    50,
    true
);

-- 2. Insertar la empresa de transporte ETNCASA para M-09
DO $$
DECLARE
    ruta_ida_id UUID;
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'ETNCASA M-09 - Paradero Nuevo California → Nuevo Trujillo (Ida)' LIMIT 1;
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'ETNCASA M-09 - Nuevo Trujillo → Paradero Nuevo California (Vuelta)' LIMIT 1;

    INSERT INTO transport_companies (route_id, name, route_name, frequency_min, fare, phone, email, reliability_score, active) VALUES
    (ruta_ida_id, 'Empresa de Transporte Nuevo California S.A. - ETNCASA', 'M-09 Paradero Nuevo California - Nuevo Trujillo (Ida)', 10, 2.00, '+51 44 987654', 'informes@etncasa.com.pe', 0.85, true),
    (ruta_vuelta_id, 'Empresa de Transporte Nuevo California S.A. - ETNCASA', 'M-09 Nuevo Trujillo - Paradero Nuevo California (Vuelta)', 10, 2.00, '+51 44 987654', 'informes@etncasa.com.pe', 0.85, true);
END $$;

-- 3. Insertar paradas de bus para la ruta M-09 IDA (72 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_ida_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'ETNCASA M-09 - Paradero Nuevo California → Nuevo Trujillo (Ida)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio en Victor Larco (Paradero Nuevo California)
    ('Bolivia, 620', -8.124000, -78.975000, 'Bolivia 620 - Terminal Inicio', ruta_ida_id, true, true, true),
    ('Avenida Libertad, 373', -8.150000, -78.948000, 'Av. Libertad 373', ruta_ida_id, false, true, true),
    ('Los Desamparados, 3', -8.149000, -78.950000, 'Los Desamparados 3', ruta_ida_id, false, false, true),
    ('Los Desamparados, 405', -8.147000, -78.954000, 'Los Desamparados 405', ruta_ida_id, false, false, true),
    ('Los Desamparados, 329a', -8.146000, -78.956000, 'Los Desamparados 329a', ruta_ida_id, false, false, true),
    ('Los Desamparados, 209', -8.145000, -78.958000, 'Los Desamparados 209', ruta_ida_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 384', -8.144000, -78.960000, 'Av. Víctor Larco Herrera 384', ruta_ida_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 580', -8.143000, -78.962000, 'Av. Víctor Larco Herrera 580', ruta_ida_id, false, true, true),
    ('Avenida Víctor Larco Herrera, 878', -8.142000, -78.964000, 'Av. Víctor Larco Herrera 878', ruta_ida_id, false, false, true),
    ('Avenida Larco, 994', -8.141000, -78.966000, 'Av. Larco 994', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1170', -8.140000, -78.968000, 'Av. Larco 1170', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1290', -8.139000, -78.970000, 'Av. Larco 1290', ruta_ida_id, false, false, true),
    ('Av. Víctor Raúl Haya De La Torre / Av. Víctor Larco', -8.138500, -78.971000, 'Av. Víctor Raúl Haya De La Torre con Av. Víctor Larco', ruta_ida_id, false, true, true),
    ('Avenida Larco, 1715', -8.137000, -78.974000, 'Av. Larco 1715', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1514', -8.136500, -78.975000, 'Av. Larco 1514', ruta_ida_id, false, false, true),
    ('Avenida Larco, 1229', -8.136000, -78.976000, 'Av. Larco 1229', ruta_ida_id, false, false, true),
    
    -- Av. América Sur
    ('Avenida América Sur, 3959', -8.134000, -78.980000, 'Av. América Sur 3959', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3811', -8.133000, -78.982000, 'Av. América Sur 3811', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3500', -8.132000, -78.984000, 'Av. América Sur 3500', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3145', -8.131000, -78.986000, 'Av. América Sur 3145', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3134', -8.130500, -78.987000, 'Av. América Sur 3134', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2847', -8.130000, -78.988000, 'Av. América Sur 2847', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2709', -8.129000, -78.990000, 'Av. América Sur 2709', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2507', -8.128000, -78.992000, 'Av. América Sur 2507', ruta_ida_id, false, true, true),
    ('Avenida América Sur, 2415', -8.127000, -78.994000, 'Av. América Sur 2415', ruta_ida_id, false, false, true),
    ('Manco Inca, 112', -8.126000, -78.996000, 'Manco Inca 112', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2169', -8.125000, -78.998000, 'Av. América Sur 2169', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2009', -8.124000, -79.000000, 'Av. América Sur 2009', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1753', -8.123000, -79.002000, 'Av. América Sur 1753', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1459', -8.122000, -79.004000, 'Av. América Sur 1459', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1315', -8.121000, -79.006000, 'Av. América Sur 1315', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1125', -8.120000, -79.008000, 'Av. América Sur 1125', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 921', -8.119000, -79.010000, 'Av. América Sur 921', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 735', -8.118000, -79.012000, 'Av. América Sur 735', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 483', -8.117000, -79.014000, 'Av. América Sur 483', ruta_ida_id, false, true, true),
    ('Avenida América Sur, 447', -8.116000, -79.016000, 'Av. América Sur 447', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 283', -8.115000, -79.018000, 'Av. América Sur 283', ruta_ida_id, false, false, true),
    
    -- Av. América Norte
    ('Avenida América Norte, 164', -8.113500, -79.020000, 'Av. América Norte 164', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 460', -8.112500, -79.022000, 'Av. América Norte 460', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 682', -8.111000, -79.024000, 'Av. América Norte 682', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 879', -8.110000, -79.026000, 'Av. América Norte 879', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 1076', -8.109000, -79.028000, 'Av. América Norte 1076', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 1335', -8.108000, -79.030000, 'Av. América Norte 1335', ruta_ida_id, false, true, true),
    ('Avenida América Norte, 1698', -8.107000, -79.032000, 'Av. América Norte 1698', ruta_ida_id, false, false, true),
    
    -- Av. Túpac Amaru
    ('Avenida Túpac Amaru, 802', -8.124000, -79.032000, 'Av. Túpac Amaru 802', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 916', -8.123000, -79.034000, 'Av. Túpac Amaru 916', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 1002', -8.122000, -79.036000, 'Av. Túpac Amaru 1002', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 1230', -8.121000, -79.038000, 'Av. Túpac Amaru 1230', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 1302', -8.120000, -79.040000, 'Av. Túpac Amaru 1302', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 1520', -8.119000, -79.042000, 'Av. Túpac Amaru 1520', ruta_ida_id, false, true, true),
    ('Avenida Túpac Amaru, 1750', -8.118000, -79.044000, 'Av. Túpac Amaru 1750', ruta_ida_id, false, false, true),
    
    -- Av. Tahuantinsuyo
    ('Avenida Tahuantinsuyo, 874', -8.117000, -79.046000, 'Av. Tahuantinsuyo 874', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1080', -8.116000, -79.048000, 'Av. Tahuantinsuyo 1080', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1280', -8.115000, -79.050000, 'Av. Tahuantinsuyo 1280', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1478', -8.114000, -79.052000, 'Av. Tahuantinsuyo 1478', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1688', -8.113000, -79.054000, 'Av. Tahuantinsuyo 1688', ruta_ida_id, false, true, true),
    ('Avenida Tahuantinsuyo, 1882', -8.112000, -79.056000, 'Av. Tahuantinsuyo 1882', ruta_ida_id, false, false, true),
    
    -- La Esperanza
    ('Avenida José Gabriel Condorcanqui, 2056', -8.111000, -79.058000, 'Av. José Gabriel Condorcanqui 2056', ruta_ida_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 2290', -8.109000, -79.060000, 'Av. José Gabriel Condorcanqui 2290', ruta_ida_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 2492', -8.107000, -79.062000, 'Av. José Gabriel Condorcanqui 2492', ruta_ida_id, false, false, true),
    ('Ave. Indoamerica/Ave. Condorcanqui', -8.105000, -79.064000, 'Av. Indoamerica con Av. Condorcanqui', ruta_ida_id, false, true, true),
    ('Avenida Indo America 393', -8.103000, -79.066000, 'Av. Indo America 393', ruta_ida_id, false, false, true),
    ('Instituto San Carlos', -8.101000, -79.068000, 'Instituto San Carlos', ruta_ida_id, false, true, true),
    ('Avenida Indo America, 612', -8.099000, -79.070000, 'Av. Indo America 612', ruta_ida_id, false, false, true),
    ('Avenida Indo America, 27', -8.097000, -79.072000, 'Av. Indo America 27', ruta_ida_id, false, false, true),
    ('Avenida Indo America, 19', -8.095000, -79.074000, 'Av. Indo America 19', ruta_ida_id, false, false, true),
    ('Calle 13 7', -8.093000, -79.076000, 'Calle 13 7', ruta_ida_id, false, false, true),
    ('Calle 13 5', -8.091000, -79.078000, 'Calle 13 5', ruta_ida_id, false, false, true),
    ('Calle 13', -8.089000, -79.080000, 'Calle 13', ruta_ida_id, false, false, true),
    ('Avenida D', -8.087000, -79.082000, 'Av. D', ruta_ida_id, false, false, true),
    
    -- Terminal Final Nuevo Trujillo
    ('Ave. San Pedro/Huayna Capac', -8.068000, -79.122000, 'Av. San Pedro con Huayna Capac', ruta_ida_id, false, true, true),
    ('Avenida Los Sauces', -8.065000, -79.123456, 'Av. Los Sauces - Terminal Final', ruta_ida_id, true, true, true);
END $$;

-- 4. Insertar paradas de bus para la ruta M-09 VUELTA (81 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'ETNCASA M-09 - Nuevo Trujillo → Paradero Nuevo California (Vuelta)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio en Huanchaco (Nuevo Trujillo)
    ('Avenida Los Sauces', -8.065000, -79.123456, 'Av. Los Sauces - Terminal Inicio', ruta_vuelta_id, true, true, true),
    ('Las Magnolias/Los Alisos', -8.067000, -79.121000, 'Las Magnolias con Los Alisos', ruta_vuelta_id, false, false, true),
    ('Las Magnolias/ Manco Kapak', -8.069000, -79.119000, 'Las Magnolias con Manco Kapak', ruta_vuelta_id, false, false, true),
    ('Las Magnolias/Atahualpa', -8.071000, -79.117000, 'Las Magnolias con Atahualpa', ruta_vuelta_id, false, false, true),
    ('Las Magnolias 838', -8.073000, -79.115000, 'Las Magnolias 838', ruta_vuelta_id, false, false, true),
    ('Las Magnolias/Av. Pisaac', -8.075000, -79.113000, 'Las Magnolias con Av. Pisaac', ruta_vuelta_id, false, true, true),
    ('Ave. Pisaac / Calle Pachacutec', -8.077000, -79.111000, 'Av. Pisaac con Calle Pachacutec', ruta_vuelta_id, false, false, true),
    ('Cajabamba, 1703', -8.079000, -79.109000, 'Cajabamba 1703', ruta_vuelta_id, false, false, true),
    ('Calle Cajabamba / Calle Huiracocha', -8.081000, -79.107000, 'Calle Cajabamba con Calle Huiracocha', ruta_vuelta_id, false, false, true),
    ('Calle Cajabamba / Ave. Nuevo Trujillo', -8.083000, -79.105000, 'Calle Cajabamba con Av. Nuevo Trujillo', ruta_vuelta_id, false, true, true),
    ('Parada De Bus', -8.085000, -79.103000, 'Parada de Bus Nuevo Trujillo', ruta_vuelta_id, false, true, true),
    ('Ave. Cardenales / Ave. Fujimori', -8.087000, -79.101000, 'Av. Cardenales con Av. Fujimori', ruta_vuelta_id, false, false, true),
    
    -- Zona Calle 13
    ('Calle 13', -8.089000, -79.099000, 'Calle 13 - Punto 1', ruta_vuelta_id, false, false, true),
    ('Calle 13', -8.090000, -79.098000, 'Calle 13 - Punto 2', ruta_vuelta_id, false, false, true),
    ('Calle 13 5', -8.091000, -79.097000, 'Calle 13 5', ruta_vuelta_id, false, false, true),
    ('Calle 13 26', -8.092000, -79.096000, 'Calle 13 26', ruta_vuelta_id, false, false, true),
    ('Avenida Indo America, 1099b', -8.093000, -79.095000, 'Av. Indo America 1099b', ruta_vuelta_id, false, false, true),
    ('Avenida Indo America, 650', -8.094000, -79.094000, 'Av. Indo America 650', ruta_vuelta_id, false, false, true),
    ('Jirón Nicolás De Piérola, 433', -8.095000, -79.093000, 'Jr. Nicolás De Piérola 433', ruta_vuelta_id, false, false, true),
    ('Ave. Indoamerica/Jerusalén', -8.096000, -79.092000, 'Av. Indoamerica con Jerusalén', ruta_vuelta_id, false, false, true),
    ('Ave. Indoamerica/Ave. Condorcanqui', -8.097000, -79.091000, 'Av. Indoamerica con Av. Condorcanqui', ruta_vuelta_id, false, true, true),
    
    -- La Esperanza
    ('Avenida José Gabriel Condorcanqui, 2505', -8.105000, -79.062000, 'Av. José Gabriel Condorcanqui 2505', ruta_vuelta_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 2313', -8.107000, -79.060000, 'Av. José Gabriel Condorcanqui 2313', ruta_vuelta_id, false, false, true),
    ('Jiron El Cairo, 112', -8.109000, -79.058000, 'Jr. El Cairo 112', ruta_vuelta_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 1923', -8.111000, -79.056000, 'Av. José Gabriel Condorcanqui 1923', ruta_vuelta_id, false, false, true),
    
    -- Av. Tahuantinsuyo
    ('Avenida Tahuantinsuyo, 1701', -8.113000, -79.054000, 'Av. Tahuantinsuyo 1701', ruta_vuelta_id, false, true, true),
    ('Avenida Tahuantinsuyo, 1505', -8.114000, -79.052000, 'Av. Tahuantinsuyo 1505', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1318', -8.115000, -79.050000, 'Av. Tahuantinsuyo 1318', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1111', -8.116000, -79.048000, 'Av. Tahuantinsuyo 1111', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 915', -8.117000, -79.046000, 'Av. Tahuantinsuyo 915', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 675', -8.118000, -79.044000, 'Av. Tahuantinsuyo 675', ruta_vuelta_id, false, false, true),
    
    -- Av. Túpac Amaru
    ('Avenida Túpac Amaru, 1605', -8.119000, -79.042000, 'Av. Túpac Amaru 1605', ruta_vuelta_id, false, true, true),
    ('Avenida Túpac Amaru, 1409', -8.120000, -79.040000, 'Av. Túpac Amaru 1409', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1351', -8.121000, -79.038000, 'Av. Túpac Amaru 1351', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1109', -8.122000, -79.036000, 'Av. Túpac Amaru 1109', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 985', -8.123000, -79.034000, 'Av. Túpac Amaru 985', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 835', -8.124000, -79.032000, 'Av. Túpac Amaru 835', ruta_vuelta_id, false, false, true),
    
    -- Av. América Norte
    ('Avenida América Norte, 1765', -8.108000, -79.030000, 'Av. América Norte 1765', ruta_vuelta_id, false, true, true),
    ('Avenida América Norte, 1379', -8.109000, -79.028000, 'Av. América Norte 1379', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 1125', -8.110000, -79.026000, 'Av. América Norte 1125', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 901', -8.111000, -79.024000, 'Av. América Norte 901', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 789', -8.111500, -79.023000, 'Av. América Norte 789', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 527', -8.112500, -79.022000, 'Av. América Norte 527', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 217', -8.113500, -79.020000, 'Av. América Norte 217', ruta_vuelta_id, false, true, true),
    
    -- Av. América Sur
    ('Avenida América Sur, 244', -8.115000, -79.018000, 'Av. América Sur 244', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 348', -8.116000, -79.016000, 'Av. América Sur 348', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 490', -8.117000, -79.014000, 'Av. América Sur 490', ruta_vuelta_id, false, true, true),
    ('Guzmán Barrón, 387', -8.118000, -79.012000, 'Guzmán Barrón 387', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 898', -8.119000, -79.010000, 'Av. América Sur 898', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1102', -8.120000, -79.008000, 'Av. América Sur 1102', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1280', -8.121000, -79.006000, 'Av. América Sur 1280', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1386', -8.122000, -79.004000, 'Av. América Sur 1386', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1610', -8.123000, -79.002000, 'Av. América Sur 1610', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 1986', -8.124000, -79.000000, 'Av. América Sur 1986', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2156', -8.125000, -78.998000, 'Av. América Sur 2156', ruta_vuelta_id, false, true, true),
    ('Avenida América Sur, 2368', -8.126000, -78.996000, 'Av. América Sur 2368', ruta_vuelta_id, false, false, true),
    ('Avenida Moche, 999', -8.127000, -78.994000, 'Av. Moche 999', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2490', -8.128000, -78.992000, 'Av. América Sur 2490', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2634', -8.129000, -78.990000, 'Av. América Sur 2634', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 2860', -8.130000, -78.988000, 'Av. América Sur 2860', ruta_vuelta_id, false, false, true),
    ('Bulgaria, 124', -8.131000, -78.986000, 'Bulgaria 124', ruta_vuelta_id, false, false, true),
    ('Republica Dominicana, 15', -8.132000, -78.984000, 'Republica Dominicana 15', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 917', -8.132500, -78.983000, 'Av. América Sur 917', ruta_vuelta_id, false, false, true),
    
    -- Victor Larco
    ('Avenida América Sur, 3704', -8.133000, -78.982000, 'Av. América Sur 3704', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3925', -8.134000, -78.980000, 'Av. América Sur 3925', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1196', -8.135000, -78.978000, 'Av. Larco 1196', ruta_vuelta_id, false, true, true),
    ('La Libertad 773, 1290', -8.136000, -78.976000, 'La Libertad 773, 1290', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1680', -8.137000, -78.974000, 'Av. Larco 1680', ruta_vuelta_id, false, false, true),
    ('La Libertad 773, 1884', -8.138000, -78.972000, 'La Libertad 773, 1884', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 2179', -8.139000, -78.970000, 'Av. Larco 2179', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1205', -8.140000, -78.968000, 'Av. Larco 1205', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 1017', -8.141000, -78.966000, 'Av. Larco 1017', ruta_vuelta_id, false, false, true),
    ('Avenida Larco, 904', -8.142000, -78.964000, 'Av. Larco 904', ruta_vuelta_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 627', -8.143000, -78.962000, 'Av. Víctor Larco Herrera 627', ruta_vuelta_id, false, true, true),
    ('Avenida Víctor Larco Herrera, 417', -8.144000, -78.960000, 'Av. Víctor Larco Herrera 417', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 196', -8.145000, -78.958000, 'Los Desamparados 196', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 250', -8.146000, -78.956000, 'Los Desamparados 250', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 380', -8.147000, -78.954000, 'Los Desamparados 380', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 449', -8.148000, -78.952000, 'Los Desamparados 449', ruta_vuelta_id, false, false, true),
    ('Los Desamparados, 556', -8.149000, -78.950000, 'Los Desamparados 556', ruta_vuelta_id, false, false, true),
    ('Avenida Libertad, 395', -8.150000, -78.948000, 'Av. Libertad 395 - Terminal Final', ruta_vuelta_id, true, true, true);
END $$;


-------------------------------------------------------------------------------------------------------------------------------------------------------

-- ============================================
-- INSERCIÓN DE DATOS PARA ETNCASA - RUTAS ADICIONALES
-- Empresa de Transporte Nuevo California S.A.
-- Ruta: Grifo El Reposo → El Sol (Nuevo Trujillo)
-- Ruta: Grifo El Reposo → Paradero Nuevo California (Variante)
-- Tarifa: S/ 2.00
-- ACTUALIZADO con columna 'active' en bus_stops
-- ============================================

-- 1. Insertar las rutas de transporte
INSERT INTO transport_routes (name, description, coordinates, distance_km, estimated_duration_min, active) VALUES
(
    'ETNCASA - Grifo El Reposo → El Sol (Nuevo Trujillo)',
    'Ruta ETNCASA extendida: Grifo El Reposo - El Sol. Cubre 101 paradas desde Huanchaco hasta Nuevo Trujillo/El Sol pasando por La Esperanza, Centro y Universidad',
    '[
        [-79.089167, -8.079444],
        [-79.075000, -8.095000],
        [-79.060000, -8.105000],
        [-79.045000, -8.110000],
        [-79.030000, -8.112500],
        [-79.020000, -8.115000],
        [-79.010000, -8.117000],
        [-79.000000, -8.119000],
        [-78.990000, -8.100000],
        [-78.980000, -8.085000],
        [-79.000000, -8.070000],
        [-79.050000, -8.075000],
        [-79.100000, -8.070000],
        [-79.123456, -8.065000]
    ]'::jsonb,
    32.5,
    85,
    true
),
(
    'ETNCASA - Grifo El Reposo → Paradero Nuevo California (Variante)',
    'Ruta ETNCASA variante: Grifo El Reposo - Paradero Nuevo California. Cubre 66 paradas con ruta alternativa por América Oeste',
    '[
        [-79.089167, -8.079444],
        [-79.075000, -8.095000],
        [-79.060000, -8.105000],
        [-79.045000, -8.110000],
        [-79.030000, -8.112500],
        [-79.020000, -8.115000],
        [-79.010000, -8.117000],
        [-79.000000, -8.119000],
        [-78.990000, -8.120000],
        [-78.975000, -8.124000]
    ]'::jsonb,
    24.0,
    70,
    true
),
(
    'ETNCASA - Paradero Nuevo California → Grifo El Reposo (Variante)',
    'Ruta ETNCASA variante (vuelta): Paradero Nuevo California - Grifo El Reposo. Cubre 65 paradas con ruta alternativa',
    '[
        [-78.975000, -8.124000],
        [-78.990000, -8.120000],
        [-79.000000, -8.119000],
        [-79.010000, -8.117000],
        [-79.020000, -8.115000],
        [-79.030000, -8.112500],
        [-79.045000, -8.110000],
        [-79.060000, -8.105000],
        [-79.075000, -8.095000],
        [-79.089167, -8.079444]
    ]'::jsonb,
    24.0,
    70,
    true
);

-- 2. Insertar la empresa de transporte ETNCASA para las rutas nuevas
DO $$
DECLARE
    ruta_sol_id UUID;
    ruta_variante_ida_id UUID;
    ruta_variante_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_sol_id FROM transport_routes WHERE name = 'ETNCASA - Grifo El Reposo → El Sol (Nuevo Trujillo)' LIMIT 1;
    SELECT id INTO ruta_variante_ida_id FROM transport_routes WHERE name = 'ETNCASA - Grifo El Reposo → Paradero Nuevo California (Variante)' LIMIT 1;
    SELECT id INTO ruta_variante_vuelta_id FROM transport_routes WHERE name = 'ETNCASA - Paradero Nuevo California → Grifo El Reposo (Variante)' LIMIT 1;

    INSERT INTO transport_companies (route_id, name, route_name, frequency_min, fare, phone, email, reliability_score, active) VALUES
    (ruta_sol_id, 'Empresa de Transporte Nuevo California S.A. - ETNCASA', 'Grifo El Reposo - El Sol (Nuevo Trujillo)', 12, 2.00, '+51 44 987654', 'informes@etncasa.com.pe', 0.83, true),
    (ruta_variante_ida_id, 'Empresa de Transporte Nuevo California S.A. - ETNCASA', 'Grifo El Reposo - Paradero Nuevo California (Variante)', 10, 2.00, '+51 44 987654', 'informes@etncasa.com.pe', 0.82, true),
    (ruta_variante_vuelta_id, 'Empresa de Transporte Nuevo California S.A. - ETNCASA', 'Paradero Nuevo California - Grifo El Reposo (Variante)', 10, 2.00, '+51 44 987654', 'informes@etncasa.com.pe', 0.82, true);
END $$;

-- 3. Insertar paradas principales para Grifo El Reposo → El Sol (101 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_sol_id UUID;
BEGIN
    SELECT id INTO ruta_sol_id FROM transport_routes WHERE name = 'ETNCASA - Grifo El Reposo → El Sol (Nuevo Trujillo)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio en Huanchaco
    ('Grifo El Reposo', -8.079444, -79.089167, 'Autopista Panamericana Norte 1330', ruta_sol_id, true, true, true),
    ('Autopista Panamericana Norte 1330', -8.080000, -79.088000, 'Autopista Panamericana Norte 1330', ruta_sol_id, false, false, true),
    ('Avenida Miguel Grau, 573', -8.085000, -79.082000, 'Av. Miguel Grau 573', ruta_sol_id, false, false, true),
    ('Av. Miguel Grau / Manuel Sabogal', -8.087000, -79.080000, 'Av. Miguel Grau con Manuel Sabogal', ruta_sol_id, false, true, true),
    ('Parada De Bus', -8.091000, -79.076000, 'Parada de Bus Central', ruta_sol_id, false, true, true),
    ('Ave. Grau / Ave. Pachacútec', -8.099000, -79.068000, 'Av. Grau con Av. Pachacútec', ruta_sol_id, false, true, true),
    
    -- La Esperanza (Condorcanqui/Tahuantinsuyo)
    ('Avenida José Gabriel Condorcanqui, 2313', -8.107000, -79.060000, 'Av. José Gabriel Condorcanqui 2313', ruta_sol_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1701', -8.113000, -79.054000, 'Av. Tahuantinsuyo 1701', ruta_sol_id, false, true, true),
    ('Avenida Tahuantinsuyo, 1111', -8.116000, -79.048000, 'Av. Tahuantinsuyo 1111', ruta_sol_id, false, false, true),
    ('Avenida Túpac Amaru, 1605', -8.119000, -79.042000, 'Av. Túpac Amaru 1605', ruta_sol_id, false, true, true),
    ('Avenida Túpac Amaru, 1109', -8.122000, -79.036000, 'Av. Túpac Amaru 1109', ruta_sol_id, false, false, true),
    
    -- Zona Centro (América Norte)
    ('Avenida América Norte, 1765', -8.108000, -79.030000, 'Av. América Norte 1765', ruta_sol_id, false, true, true),
    ('Avenida América Norte, 901', -8.111000, -79.024000, 'Av. América Norte 901', ruta_sol_id, false, false, true),
    ('Avenida América Norte, 217', -8.113500, -79.020000, 'Av. América Norte 217', ruta_sol_id, false, true, true),
    ('Avenida América Sur, 244', -8.115000, -79.018000, 'Av. América Sur 244', ruta_sol_id, false, false, true),
    
    -- Zona César Vallejo
    ('Avenida César Vallejo, 1013', -8.110000, -79.035000, 'Av. César Vallejo 1013', ruta_sol_id, false, false, true),
    ('Avenida César Vallejo, 721', -8.109500, -79.034000, 'Av. César Vallejo 721', ruta_sol_id, false, false, true),
    ('Avenida César Vallejo, 519', -8.109000, -79.033000, 'Av. César Vallejo 519', ruta_sol_id, false, false, true),
    ('Avenida César Vallejo, 383', -8.108500, -79.032000, 'Av. César Vallejo 383', ruta_sol_id, false, false, true),
    ('Avenida César Vallejo, 213', -8.108000, -79.031000, 'Av. César Vallejo 213', ruta_sol_id, false, true, true),
    
    -- Zona Los Incas
    ('Avenida Los Incas, 935', -8.107000, -79.030000, 'Av. Los Incas 935', ruta_sol_id, false, false, true),
    ('Avenida Los Incas, 643', -8.106000, -79.029000, 'Av. Los Incas 643', ruta_sol_id, false, false, true),
    ('Avenida Los Incas, 313', -8.105000, -79.028000, 'Av. Los Incas 313', ruta_sol_id, false, false, true),
    ('Avenida Los Incas, 131', -8.104000, -79.027000, 'Av. Los Incas 131', ruta_sol_id, false, false, true),
    
    -- Zona Panamá/España
    ('Panamá, 307', -8.103000, -79.026000, 'Panamá 307', ruta_sol_id, false, false, true),
    ('Panamá, 209', -8.102000, -79.025000, 'Panamá 209', ruta_sol_id, false, false, true),
    ('Avenida España, 2598a', -8.101000, -79.024000, 'Av. España 2598a', ruta_sol_id, false, false, true),
    ('Avenida España, 2680', -8.100000, -79.023000, 'Av. España 2680', ruta_sol_id, false, false, true),
    ('Avenida España, 2768', -8.099000, -79.022000, 'Av. España 2768', ruta_sol_id, false, false, true),
    ('Avenida España, 258', -8.098000, -79.021000, 'Av. España 258', ruta_sol_id, false, true, true),
    ('Avenida España, 397', -8.097000, -79.020000, 'Av. España 397', ruta_sol_id, false, false, true),
    ('Psj. San Luis, 110', -8.096000, -79.019000, 'Psj. San Luis 110', ruta_sol_id, false, false, true),
    
    -- Universidad Nacional de Trujillo
    ('Avenida Juan Pablo Ii, 152', -8.112000, -79.037000, 'Av. Juan Pablo II 152', ruta_sol_id, false, true, true),
    ('Universidad Nacional De Trujillo', -8.112500, -79.035556, 'Entrada Principal UNT', ruta_sol_id, false, true, true),
    
    -- Zona Mansiche (Roma/Nápoles)
    ('Avenida Roma, 511', -8.111000, -79.034000, 'Av. Roma 511', ruta_sol_id, false, false, true),
    ('Avenida Roma, 413', -8.110500, -79.033500, 'Av. Roma 413', ruta_sol_id, false, false, true),
    ('Napoles, 179', -8.110000, -79.033000, 'Napoles 179', ruta_sol_id, false, false, true),
    ('Avenida Mansiche, 666', -8.109000, -79.032000, 'Av. Mansiche 666', ruta_sol_id, false, false, true),
    ('Los Zafiros, 165', -8.108000, -79.031000, 'Los Zafiros 165', ruta_sol_id, false, false, true),
    ('Avenida Mansiche, 1084', -8.107000, -79.030000, 'Av. Mansiche 1084', ruta_sol_id, false, false, true),
    ('Avenida Mansiche, 1366', -8.106000, -79.029000, 'Av. Mansiche 1366', ruta_sol_id, false, true, true),
    
    -- Zona Pablo Casals/La Esperanza
    ('Avenida Pablo Casals, 561', -8.118000, -79.057000, 'Av. Pablo Casals 561', ruta_sol_id, false, false, true),
    ('Avenida Pablo Casals, 416', -8.117500, -79.058000, 'Av. Pablo Casals 416', ruta_sol_id, false, true, true),
    ('Calle Espinela, 6', -8.117000, -79.059000, 'Calle Espinela 6', ruta_sol_id, false, false, true),
    ('Cuarzo, 209', -8.116500, -79.060000, 'Cuarzo 209', ruta_sol_id, false, false, true),
    ('Calle Cristal, 349', -8.116000, -79.061000, 'Calle Cristal 349', ruta_sol_id, false, false, true),
    ('Calle Cristal, 348', -8.115500, -79.062000, 'Calle Cristal 348', ruta_sol_id, false, false, true),
    ('Cristal, 464', -8.115000, -79.063000, 'Cristal 464', ruta_sol_id, false, false, true),
    
    -- Zona Nicolás de Piérola
    ('Avenida Nicolás De Piérola, 1545', -8.114500, -79.064000, 'Av. Nicolás De Piérola 1545', ruta_sol_id, false, false, true),
    ('Avenida Nicolás De Piérola, 1800', -8.115000, -79.063000, 'Av. Nicolás De Piérola 1800', ruta_sol_id, false, false, true),
    ('Avenida Nicolás De Piérola, 1836', -8.114000, -79.065000, 'Av. Nicolás De Piérola 1836', ruta_sol_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 1084', -8.113000, -79.067000, 'Av. José Gabriel Condorcanqui 1084', ruta_sol_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 1226', -8.112000, -79.069000, 'Av. José Gabriel Condorcanqui 1226', ruta_sol_id, false, false, true),
    
    -- Zona Guadalupe Victoria
    ('Guadalupe Victoria, 264', -8.111000, -79.071000, 'Guadalupe Victoria 264', ruta_sol_id, false, false, true),
    ('Guadalupe Victoria, 416', -8.110500, -79.072000, 'Guadalupe Victoria 416', ruta_sol_id, false, false, true),
    ('Guadalupe Victoria 685', -8.110000, -79.073000, 'Guadalupe Victoria 685', ruta_sol_id, false, false, true),
    ('Guadalupe Victoria 451', -8.109500, -79.074000, 'Guadalupe Victoria 451', ruta_sol_id, false, false, true),
    ('Mateo Del Toro Y Zambrano 1099', -8.109000, -79.075000, 'Mateo Del Toro Y Zambrano 1099', ruta_sol_id, false, false, true),
    
    -- Zona San Pablo
    ('San Pablo 332', -8.108000, -79.076000, 'San Pablo 332', ruta_sol_id, false, false, true),
    ('San Pablo 686', -8.107000, -79.077000, 'San Pablo 686', ruta_sol_id, false, false, true),
    
    -- Zona Egipto/Cahuide
    ('Egipto, 1174', -8.100000, -79.088000, 'Egipto 1174', ruta_sol_id, false, false, true),
    ('Ave. Cahuide / Calle 9', -8.098000, -79.090000, 'Av. Cahuide con Calle 9', ruta_sol_id, false, false, true),
    ('Cahuide, 1146', -8.097000, -79.091000, 'Cahuide 1146', ruta_sol_id, false, false, true),
    ('Calle Canal De Suez, 1199', -8.096000, -79.092000, 'Calle Canal De Suez 1199', ruta_sol_id, false, false, true),
    ('Avenida Indo America, 1225', -8.095000, -79.093000, 'Av. Indo America 1225', ruta_sol_id, false, true, true),
    
    -- Terminal Final Nuevo Trujillo (El Sol)
    ('Calle 13 7', -8.093000, -79.076000, 'Calle 13 7', ruta_sol_id, false, false, true),
    ('Calle 13 5', -8.091000, -79.078000, 'Calle 13 5', ruta_sol_id, false, false, true),
    ('Calle 13', -8.089000, -79.080000, 'Calle 13', ruta_sol_id, false, false, true),
    ('Avenida D', -8.087000, -79.082000, 'Av. D', ruta_sol_id, false, false, true),
    ('Parada De Bus', -8.086000, -79.102000, 'Parada de Bus Nuevo Trujillo', ruta_sol_id, false, true, true),
    ('Av. Nuevo Trujillo/Av. San Pedro', -8.065000, -79.123456, 'Av. Nuevo Trujillo con Av. San Pedro - Terminal El Sol', ruta_sol_id, true, true, true);
END $$;

-- 4. Insertar paradas para Grifo El Reposo → Paradero Nuevo California (Variante - 66 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_variante_ida_id UUID;
BEGIN
    SELECT id INTO ruta_variante_ida_id FROM transport_routes WHERE name = 'ETNCASA - Grifo El Reposo → Paradero Nuevo California (Variante)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio Huanchaco
    ('Grifo El Reposo', -8.079444, -79.089167, 'Autopista Panamericana Norte 1330', ruta_variante_ida_id, true, true, true),
    ('Autopista Panamericana Norte 1330', -8.080000, -79.088000, 'Autopista Panamericana Norte 1330', ruta_variante_ida_id, false, false, true),
    ('Avenida Miguel Grau, 573', -8.085000, -79.082000, 'Av. Miguel Grau 573', ruta_variante_ida_id, false, false, true),
    ('Ave. Grau / Ave. Pachacútec', -8.099000, -79.068000, 'Av. Grau con Av. Pachacútec', ruta_variante_ida_id, false, true, true),
    
    -- La Esperanza
    ('Avenida Tahuantinsuyo, 1701', -8.113000, -79.054000, 'Av. Tahuantinsuyo 1701', ruta_variante_ida_id, false, true, true),
    ('Avenida Túpac Amaru, 1605', -8.119000, -79.042000, 'Av. Túpac Amaru 1605', ruta_variante_ida_id, false, true, true),
    ('Avenida Túpac Amaru, 1409', -8.120000, -79.040000, 'Av. Túpac Amaru 1409', ruta_variante_ida_id, false, false, true),
    
    -- Desvío por Pablo Casals (variante)
    ('Avenida Pablo Casals, 457', -8.118000, -79.057000, 'Av. Pablo Casals 457', ruta_variante_ida_id, false, false, true),
    ('Avenida Pablo Casals, 305', -8.117500, -79.058000, 'Av. Pablo Casals 305', ruta_variante_ida_id, false, false, true),
    ('Avenida Pablo Casals, 119', -8.117000, -79.059000, 'Av. Pablo Casals 119', ruta_variante_ida_id, false, true, true),
    ('Avenida Pablo Casals, 765', -8.116500, -79.060000, 'Av. Pablo Casals 765', ruta_variante_ida_id, false, false, true),
    ('Calle Espinela, B4', -8.116000, -79.061000, 'Calle Espinela B4', ruta_variante_ida_id, false, false, true),
    ('Avenida Pablo Casals, 579', -8.115500, -79.062000, 'Av. Pablo Casals 579', ruta_variante_ida_id, false, false, true),
    
    -- Zona América Oeste (VARIANTE)
    ('Avenida América Oeste, 592', -8.115000, -79.005000, 'Av. América Oeste 592', ruta_variante_ida_id, false, true, true),
    ('Avenida América Oeste, 830', -8.116000, -79.003000, 'Av. América Oeste 830', ruta_variante_ida_id, false, false, true),
    ('Avenida América Oeste, 921', -8.117000, -79.001000, 'Av. América Oeste 921', ruta_variante_ida_id, false, false, true),
    ('Avenida América Oeste, 13', -8.118000, -78.999000, 'Av. América Oeste 13', ruta_variante_ida_id, false, false, true),
    ('Avenida América Oeste, 1', -8.119000, -78.997000, 'Av. América Oeste 1', ruta_variante_ida_id, false, false, true),
    ('Avenida América Oeste, 615', -8.120000, -78.995000, 'Av. América Oeste 615', ruta_variante_ida_id, false, false, true),
    ('Avenida América Oeste, 5', -8.121000, -78.993000, 'Av. América Oeste 5', ruta_variante_ida_id, false, false, true),
    ('Avenida América Oeste, 24', -8.122000, -78.991000, 'Av. América Oeste 24', ruta_variante_ida_id, false, true, true),
    ('Conrado Oquillas, 396', -8.123000, -78.989000, 'Conrado Oquillas 396', ruta_variante_ida_id, false, false, true),
    
    -- Conexión a América Sur
    ('Avenida América Sur, 4416', -8.124000, -78.987000, 'Av. América Sur 4416', ruta_variante_ida_id, false, false, true),
    ('Avenida América Sur, 1490', -8.125000, -78.985000, 'Av. América Sur 1490', ruta_variante_ida_id, false, false, true),
    
    -- Victor Larco
    ('Avenida Larco, 1196', -8.135000, -78.978000, 'Av. Larco 1196', ruta_variante_ida_id, false, true, true),
    ('La Libertad 773, 1290', -8.136000, -78.976000, 'La Libertad 773, 1290', ruta_variante_ida_id, false, false, true),
    ('Avenida Larco, 1680', -8.137000, -78.974000, 'Av. Larco 1680', ruta_variante_ida_id, false, false, true),
    ('Avenida Larco, 2179', -8.139000, -78.970000, 'Av. Larco 2179', ruta_variante_ida_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 627', -8.143000, -78.962000, 'Av. Víctor Larco Herrera 627', ruta_variante_ida_id, false, true, true),
    ('Los Desamparados, 196', -8.145000, -78.958000, 'Los Desamparados 196', ruta_variante_ida_id, false, false, true),
    ('Los Desamparados, 380', -8.147000, -78.954000, 'Los Desamparados 380', ruta_variante_ida_id, false, false, true),
    ('Avenida Libertad, 395', -8.150000, -78.948000, 'Av. Libertad 395 - Terminal Final', ruta_variante_ida_id, true, true, true);
END $$;

-- 5. Insertar paradas para Paradero Nuevo California → Grifo El Reposo (Variante vuelta - 65 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_variante_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_variante_vuelta_id FROM transport_routes WHERE name = 'ETNCASA - Paradero Nuevo California → Grifo El Reposo (Variante)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio Victor Larco
    ('Bolivia, 620', -8.124000, -78.975000, 'Bolivia 620 - Terminal Inicio', ruta_variante_vuelta_id, true, true, true),
    ('Avenida Libertad, 373', -8.150000, -78.948000, 'Av. Libertad 373', ruta_variante_vuelta_id, false, true, true),
    ('Los Desamparados, 3', -8.149000, -78.950000, 'Los Desamparados 3', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Víctor Larco Herrera, 580', -8.143000, -78.962000, 'Av. Víctor Larco Herrera 580', ruta_variante_vuelta_id, false, true, true),
    ('Avenida Larco, 1290', -8.139000, -78.970000, 'Av. Larco 1290', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Larco, 1229', -8.136000, -78.976000, 'Av. Larco 1229', ruta_variante_vuelta_id, false, false, true),
    
    -- Zona América Sur
    ('Avenida América Sur, 4196', -8.133500, -78.981000, 'Av. América Sur 4196', ruta_variante_vuelta_id, false, false, true),
    ('Avenida América Sur, 4380', -8.133000, -78.982000, 'Av. América Sur 4380', ruta_variante_vuelta_id, false, false, true),
    
    -- Zona América Oeste (ruta variante de regreso)
    ('Avenida América Oeste, 92', -8.122000, -78.991000, 'Av. América Oeste 92', ruta_variante_vuelta_id, false, false, true),
    ('Avenida América Oeste, 5', -8.121000, -78.993000, 'Av. América Oeste 5', ruta_variante_vuelta_id, false, false, true),
    ('Avenida América Oeste, 24', -8.120000, -78.995000, 'Av. América Oeste 24', ruta_variante_vuelta_id, false, true, true),
    ('Avenida América Oeste, 10', -8.119000, -78.997000, 'Av. América Oeste 10', ruta_variante_vuelta_id, false, false, true),
    ('Avenida América Oeste, 415', -8.118000, -78.999000, 'Av. América Oeste 415', ruta_variante_vuelta_id, false, false, true),
    ('Calle 2, 15a', -8.117000, -79.001000, 'Calle 2 15a', ruta_variante_vuelta_id, false, false, true),
    ('Avenida América Oeste, F1', -8.116000, -79.003000, 'Av. América Oeste F1', ruta_variante_vuelta_id, false, false, true),
    ('Avenida América Oeste, 1017', -8.115500, -79.004000, 'Av. América Oeste 1017', ruta_variante_vuelta_id, false, false, true),
    ('Avenida América Oeste, 821', -8.115000, -79.005000, 'Av. América Oeste 821', ruta_variante_vuelta_id, false, false, true),
    ('Avenida América Oeste, 627', -8.114500, -79.006000, 'Av. América Oeste 627', ruta_variante_vuelta_id, false, true, true),
    
    -- Regreso por Pablo Casals
    ('Avenida Pablo Casals, 561', -8.118000, -79.057000, 'Av. Pablo Casals 561', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Pablo Casals, 416', -8.117500, -79.058000, 'Av. Pablo Casals 416', ruta_variante_vuelta_id, false, true, true),
    ('Avenida Pablo Casals, 718', -8.117000, -79.059000, 'Av. Pablo Casals 718', ruta_variante_vuelta_id, false, false, true),
    ('Avenida América Oeste, 119', -8.116500, -79.060000, 'Av. América Oeste 119', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Pablo Casals, 298', -8.117000, -79.059000, 'Av. Pablo Casals 298', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Pablo Casals, 392', -8.118000, -79.057000, 'Av. Pablo Casals 392', ruta_variante_vuelta_id, false, true, true),
    
    -- La Esperanza (Túpac Amaru/Tahuantinsuyo)
    ('Avenida Túpac Amaru, 1302', -8.120000, -79.040000, 'Av. Túpac Amaru 1302', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1750', -8.118000, -79.044000, 'Av. Túpac Amaru 1750', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 874', -8.117000, -79.046000, 'Av. Tahuantinsuyo 874', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1688', -8.113000, -79.054000, 'Av. Tahuantinsuyo 1688', ruta_variante_vuelta_id, false, true, true),
    
    -- La Esperanza (Condorcanqui)
    ('Avenida José Gabriel Condorcanqui, 2056', -8.111000, -79.058000, 'Av. José Gabriel Condorcanqui 2056', ruta_variante_vuelta_id, false, false, true),
    ('Avenida José Gabriel Condorcanqui, 2492', -8.107000, -79.062000, 'Av. José Gabriel Condorcanqui 2492', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Indo America, 107', -8.105000, -79.064000, 'Av. Indo America 107', ruta_variante_vuelta_id, false, true, true),
    ('Avenida José Gabriel Condorcanqui, 11', -8.101000, -79.066000, 'Av. José Gabriel Condorcanqui 11', ruta_variante_vuelta_id, false, false, true),
    
    -- Huanchaco (final)
    ('Ave. Grau / Ave. Pachacútec', -8.097000, -79.070000, 'Av. Grau con Av. Pachacútec', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Miguel Grau, 600', -8.095000, -79.072000, 'Av. Miguel Grau 600', ruta_variante_vuelta_id, false, false, true),
    ('Avenida Miguel Grau, 309', -8.091000, -79.076000, 'Av. Miguel Grau 309', ruta_variante_vuelta_id, false, false, true),
    ('Parada De Bus', -8.089000, -79.078000, 'Parada de Bus Central', ruta_variante_vuelta_id, false, true, true),
    ('Avenida Miguel Grau, 573', -8.085000, -79.082000, 'Av. Miguel Grau 573', ruta_variante_vuelta_id, false, false, true),
    ('Autopista Panamericana Norte, 380', -8.079444, -79.089167, 'Autopista Panamericana Norte 380 - Terminal Final', ruta_variante_vuelta_id, true, true, true);
END $$;


----------------------------------------------------------------------------------------------------------------------------------------------------------------

-- ============================================
-- INSERCIÓN DE DATOS PARA ETSESA
-- Empresa de Transporte Salaverry Express S.A.
-- Ruta M-20: Alto Trujillo (El Porvenir) - Salaverry
-- Tarifa: S/ 2.00
-- Línea más larga de ETSESA (29 km, 97 paradas)
-- ACTUALIZADO con columna 'active' en bus_stops
-- ============================================

-- 1. Insertar las rutas de transporte ETSESA M-20
INSERT INTO transport_routes (name, description, coordinates, distance_km, estimated_duration_min, active) VALUES
(
    'ETSESA M-20 - Alto Trujillo → Salaverry (Ida)',
    'Ruta M-20 ETSESA: Alto Trujillo (El Porvenir) - Salaverry. Línea más larga de ETSESA con 29 km y 97 paradas. Conecta El Porvenir con el puerto de Salaverry pasando por La Esperanza, Centro y Moche',
    '[
        [-79.014722, -8.092778],
        [-79.025000, -8.100000],
        [-79.035000, -8.108000],
        [-79.042000, -8.115000],
        [-79.038000, -8.118000],
        [-79.030000, -8.120000],
        [-79.015000, -8.122000],
        [-79.000000, -8.125000],
        [-78.985000, -8.128000],
        [-78.970000, -8.132000],
        [-78.955000, -8.138000],
        [-78.940000, -8.144000],
        [-78.925000, -8.150000],
        [-78.910000, -8.156000]
    ]'::jsonb,
    29.0,
    80,
    true
),
(
    'ETSESA M-20 - Salaverry → Alto Trujillo (Vuelta)',
    'Ruta M-20 ETSESA (vuelta): Salaverry - Alto Trujillo. Cubre 97 paradas desde el puerto hasta El Porvenir',
    '[
        [-78.910000, -8.156000],
        [-78.925000, -8.150000],
        [-78.940000, -8.144000],
        [-78.955000, -8.138000],
        [-78.970000, -8.132000],
        [-78.985000, -8.128000],
        [-79.000000, -8.125000],
        [-79.015000, -8.122000],
        [-79.030000, -8.120000],
        [-79.038000, -8.118000],
        [-79.042000, -8.115000],
        [-79.035000, -8.108000],
        [-79.025000, -8.100000],
        [-79.014722, -8.092778]
    ]'::jsonb,
    29.0,
    80,
    true
);

-- 2. Insertar la empresa de transporte ETSESA
DO $$
DECLARE
    ruta_ida_id UUID;
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'ETSESA M-20 - Alto Trujillo → Salaverry (Ida)' LIMIT 1;
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'ETSESA M-20 - Salaverry → Alto Trujillo (Vuelta)' LIMIT 1;

    INSERT INTO transport_companies (route_id, name, route_name, frequency_min, fare, phone, email, reliability_score, active) VALUES
    (ruta_ida_id, 'Empresa de Transporte Salaverry Express S.A. - ETSESA', 'M-20 Alto Trujillo - Salaverry (Ida)', 15, 2.00, '+51 44 765432', 'informes@etsesa.com.pe', 0.84, true),
    (ruta_vuelta_id, 'Empresa de Transporte Salaverry Express S.A. - ETSESA', 'M-20 Salaverry - Alto Trujillo (Vuelta)', 15, 2.00, '+51 44 765432', 'informes@etsesa.com.pe', 0.84, true);
END $$;

-- 3. Insertar paradas para la ruta M-20 IDA (97 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_ida_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'ETSESA M-20 - Alto Trujillo → Salaverry (Ida)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio en Alto Trujillo (El Porvenir)
    ('Ave. 12 De Noviembre/Ave. Dinamarca', -8.092778, -79.014722, 'Av. 12 De Noviembre con Av. Dinamarca - Terminal Alto Trujillo', ruta_ida_id, true, true, true),
    ('Ave. Albania / Calle 5', -8.093500, -79.015500, 'Av. Albania con Calle 5', ruta_ida_id, false, false, true),
    ('Ave. Albania / Ave. Uno', -8.094000, -79.016000, 'Av. Albania con Av. Uno', ruta_ida_id, false, false, true),
    ('Calle 12 De Noviembre / Ave. Las Magnolias', -8.095000, -79.017000, 'Calle 12 De Noviembre con Av. Las Magnolias', ruta_ida_id, false, true, true),
    ('Calle 12 De Noviembre / Ave. Los Laureles', -8.096000, -79.018000, 'Calle 12 De Noviembre con Av. Los Laureles', ruta_ida_id, false, false, true),
    ('17 De Diciembre 2180', -8.097000, -79.019000, '17 De Diciembre 2180', ruta_ida_id, false, false, true),
    ('22 De Febrero 1070', -8.098000, -79.020000, '22 De Febrero 1070', ruta_ida_id, false, false, true),
    ('5 De Noviembre, 1915', -8.099000, -79.021000, '5 De Noviembre 1915', ruta_ida_id, false, false, true),
    ('5 De Noviembre, 1659a', -8.100000, -79.022000, '5 De Noviembre 1659a', ruta_ida_id, false, false, true),
    ('Calle 8 De Octubre, 1100', -8.101000, -79.023000, 'Calle 8 De Octubre 1100', ruta_ida_id, false, true, true),
    
    -- Zona Alfonso Ugarte
    ('Alfonso Ugarte 1588', -8.102000, -79.024000, 'Alfonso Ugarte 1588', ruta_ida_id, false, false, true),
    ('Alfonso Ugarte 1990', -8.103000, -79.025000, 'Alfonso Ugarte 1990', ruta_ida_id, false, false, true),
    ('Alfonso Ugarte 2188', -8.104000, -79.026000, 'Alfonso Ugarte 2188', ruta_ida_id, false, false, true),
    ('Jose Cabrera 691', -8.105000, -79.027000, 'Jose Cabrera 691', ruta_ida_id, false, false, true),
    ('3 De Octubre 2020', -8.106000, -79.028000, '3 De Octubre 2020', ruta_ida_id, false, false, true),
    ('Los Ángeles 900', -8.107000, -79.029000, 'Los Ángeles 900', ruta_ida_id, false, false, true),
    ('Santa Rosa 1008', -8.108000, -79.030000, 'Santa Rosa 1008', ruta_ida_id, false, false, true),
    ('Alexander Pettion, 1280', -8.109000, -79.031000, 'Alexander Pettion 1280', ruta_ida_id, false, false, true),
    ('José Castelli, 1316', -8.110000, -79.032000, 'José Castelli 1316', ruta_ida_id, false, false, true),
    ('Manuel Cedeño, 1300', -8.111000, -79.033000, 'Manuel Cedeño 1300', ruta_ida_id, false, true, true),
    
    -- Zona Blanco Encalada / La Esperanza
    ('Blanco Encalada, 1327', -8.112000, -79.034000, 'Blanco Encalada 1327', ruta_ida_id, false, false, true),
    ('Blanco Encalada, 1021', -8.113000, -79.035000, 'Blanco Encalada 1021', ruta_ida_id, false, false, true),
    ('Blanco Encalada, 815', -8.114000, -79.036000, 'Blanco Encalada 815', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1111', -8.116000, -79.048000, 'Av. Tahuantinsuyo 1111', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 915', -8.117000, -79.046000, 'Av. Tahuantinsuyo 915', ruta_ida_id, false, false, true),
    ('Avenida Tahuantinsuyo, 675', -8.118000, -79.044000, 'Av. Tahuantinsuyo 675', ruta_ida_id, false, true, true),
    
    -- Zona Túpac Amaru
    ('Avenida Túpac Amaru, 1605', -8.119000, -79.042000, 'Av. Túpac Amaru 1605', ruta_ida_id, false, true, true),
    ('Avenida Túpac Amaru, 1409', -8.120000, -79.040000, 'Av. Túpac Amaru 1409', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 1351', -8.121000, -79.038000, 'Av. Túpac Amaru 1351', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 1109', -8.122000, -79.036000, 'Av. Túpac Amaru 1109', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 985', -8.123000, -79.034000, 'Av. Túpac Amaru 985', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 835', -8.124000, -79.032000, 'Av. Túpac Amaru 835', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 615', -8.125000, -79.030000, 'Av. Túpac Amaru 615', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 415', -8.126000, -79.028000, 'Av. Túpac Amaru 415', ruta_ida_id, false, false, true),
    ('Avenida Túpac Amaru, 145', -8.127000, -79.026000, 'Av. Túpac Amaru 145', ruta_ida_id, false, false, true),
    ('Amazonas, 313', -8.128000, -79.024000, 'Amazonas 313', ruta_ida_id, false, false, true),
    
    -- Zona Centro (España/Mansiche)
    ('Avenida España, 1225', -8.112000, -79.038000, 'Av. España 1225', ruta_ida_id, false, true, true),
    ('Colegio San Juan', -8.111500, -79.037500, 'Colegio San Juan', ruta_ida_id, false, true, true),
    ('Avenida Salvador Lara 319', -8.111000, -79.037000, 'Av. Salvador Lara 319', ruta_ida_id, false, false, true),
    ('Avenida Manuel Vera Enriquez, 570', -8.110500, -79.036500, 'Av. Manuel Vera Enriquez 570', ruta_ida_id, false, false, true),
    ('Avenida América Norte, 2420', -8.110000, -79.036000, 'Av. América Norte 2420', ruta_ida_id, false, true, true),
    ('Avenida Mansiche, 666', -8.109000, -79.032000, 'Av. Mansiche 666', ruta_ida_id, false, false, true),
    
    -- Hospital y Universidad
    ('Hospital Regional', -8.115833, -79.039444, 'Hospital Regional de Trujillo', ruta_ida_id, false, true, true),
    ('Avenida Roma, 362', -8.112000, -79.036000, 'Av. Roma 362', ruta_ida_id, false, false, true),
    ('Berlin, 2', -8.111500, -79.035500, 'Berlin 2', ruta_ida_id, false, false, true),
    ('Universidad Nacional De Trujillo', -8.112500, -79.035556, 'Entrada Principal UNT', ruta_ida_id, false, true, true),
    ('Avenida Jesús De Nazareth, 79', -8.113000, -79.036000, 'Av. Jesús De Nazareth 79', ruta_ida_id, false, false, true),
    
    -- Zona Juan Pablo II
    ('Avenida Juan Pablo Ii, 212', -8.110000, -79.037000, 'Av. Juan Pablo II 212', ruta_ida_id, false, true, true),
    ('Avenida Juan Pablo Ii, 410', -8.109000, -79.038000, 'Av. Juan Pablo II 410', ruta_ida_id, false, false, true),
    ('Avenida Juan Pablo Ii, 599', -8.108000, -79.039000, 'Av. Juan Pablo II 599', ruta_ida_id, false, false, true),
    ('Avenida Juan Pablo Ii, 745', -8.108000, -79.040000, 'Av. Juan Pablo II 745', ruta_ida_id, false, false, true),
    
    -- Zona América Sur (hacia Victor Larco/Moche)
    ('Avenida América Sur, 4416', -8.124000, -78.987000, 'Av. América Sur 4416', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 1490', -8.125000, -78.985000, 'Av. América Sur 1490', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3959', -8.134000, -78.980000, 'Av. América Sur 3959', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3811', -8.133000, -78.982000, 'Av. América Sur 3811', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3500', -8.132000, -78.984000, 'Av. América Sur 3500', ruta_ida_id, false, true, true),
    ('Avenida América Sur, 3145', -8.131000, -78.986000, 'Av. América Sur 3145', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 3134', -8.130500, -78.987000, 'Av. América Sur 3134', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2847', -8.130000, -78.988000, 'Av. América Sur 2847', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2709', -8.129000, -78.990000, 'Av. América Sur 2709', ruta_ida_id, false, false, true),
    ('Avenida América Sur, 2507', -8.128000, -78.992000, 'Av. América Sur 2507', ruta_ida_id, false, true, true),
    ('Avenida América Sur, 2415', -8.127000, -78.994000, 'Av. América Sur 2415', ruta_ida_id, false, false, true),
    
    -- Zona La Marina / Moche
    ('La Marina, 1324', -8.126000, -78.996000, 'La Marina 1324', ruta_ida_id, false, false, true),
    ('La Marina, 470', -8.125000, -78.998000, 'La Marina 470', ruta_ida_id, false, false, true),
    
    -- Zona Auxiliar Panamericana Norte (hacia Salaverry)
    ('Auxiliar Panamericana Norte, 720', -8.135000, -78.965000, 'Auxiliar Panamericana Norte 720', ruta_ida_id, false, false, true),
    ('Auxiliar Panamericana Norte, 12', -8.137000, -78.960000, 'Auxiliar Panamericana Norte 12', ruta_ida_id, false, false, true),
    ('Auxiliar Panamericana Norte, 500', -8.139000, -78.955000, 'Auxiliar Panamericana Norte 500', ruta_ida_id, false, false, true),
    ('Auxiliar Panamericana Norte, 980', -8.141000, -78.950000, 'Auxiliar Panamericana Norte 980', ruta_ida_id, false, true, true),
    ('Auxiliar Panamericana Norte, 780', -8.143000, -78.945000, 'Auxiliar Panamericana Norte 780', ruta_ida_id, false, false, true),
    ('Auxiliar Panamericana Norte, 2', -8.145000, -78.940000, 'Auxiliar Panamericana Norte 2', ruta_ida_id, false, false, true),
    ('Auxiliar Panamericana Norte, 3', -8.147000, -78.935000, 'Auxiliar Panamericana Norte 3', ruta_ida_id, false, false, true),
    ('Auxiliar Panamericana Norte, 112', -8.149000, -78.930000, 'Auxiliar Panamericana Norte 112', ruta_ida_id, false, false, true),
    ('Auxiliar Panamericana Norte, 360', -8.151000, -78.925000, 'Auxiliar Panamericana Norte 360', ruta_ida_id, false, false, true),
    ('Auxiliar Panamericana Norte, 555', -8.153000, -78.920000, 'Auxiliar Panamericana Norte 555', ruta_ida_id, false, true, true),
    ('Avenida La Marina, 105', -8.155000, -78.915000, 'Av. La Marina 105', ruta_ida_id, false, false, true),
    
    -- Zona Salaverry (entrada al puerto)
    ('La Libertad 202, 209', -8.156000, -78.912000, 'La Libertad 202, 209', ruta_ida_id, false, false, true),
    ('Victor Raúl Haya De La Torre, 114', -8.157000, -78.910000, 'Victor Raúl Haya De La Torre 114', ruta_ida_id, false, true, true),
    ('José Galvez 364', -8.158000, -78.908000, 'José Galvez 364', ruta_ida_id, false, false, true),
    ('Salaverry, 644', -8.159000, -78.906000, 'Salaverry 644', ruta_ida_id, false, false, true),
    ('Salaverry, 700', -8.160000, -78.904000, 'Salaverry 700', ruta_ida_id, false, false, true),
    ('Auxiliar Panamericana Norte, 350', -8.161000, -78.902000, 'Auxiliar Panamericana Norte 350', ruta_ida_id, false, false, true),
    ('1n, 350', -8.162000, -78.900000, '1n 350', ruta_ida_id, false, false, true),
    ('Santa Catalina, 121', -8.163000, -78.898000, 'Santa Catalina 121', ruta_ida_id, false, false, true),
    ('Salaverry, 397', -8.164000, -78.896000, 'Salaverry 397', ruta_ida_id, false, true, true),
    ('Avenida Carlos Augusto Salaverry, 644', -8.165000, -78.894000, 'Av. Carlos Augusto Salaverry 644', ruta_ida_id, false, false, true),
    ('San Juan, 825', -8.166000, -78.892000, 'San Juan 825', ruta_ida_id, false, false, true),
    ('Parada De Bus', -8.167000, -78.890000, 'Parada de Bus Salaverry', ruta_ida_id, false, true, true),
    ('Salaverry, 2', -8.168000, -78.888000, 'Salaverry 2', ruta_ida_id, false, false, true),
    ('Alfredo Tello, 117', -8.169000, -78.886000, 'Alfredo Tello 117', ruta_ida_id, false, false, true),
    ('Salaverry, 105', -8.170000, -78.884000, 'Salaverry 105', ruta_ida_id, false, false, true),
    ('Calle La Marina, 699', -8.171000, -78.882000, 'Calle La Marina 699', ruta_ida_id, false, false, true),
    
    -- Terminal Final Puerto de Salaverry
    ('La Rivera, 699', -8.172000, -78.880000, 'La Rivera 699', ruta_ida_id, false, false, true),
    ('La Rivera, 605', -8.173000, -78.878000, 'La Rivera 605', ruta_ida_id, false, false, true),
    ('La Rivera, 405', -8.174000, -78.876000, 'La Rivera 405', ruta_ida_id, false, false, true),
    ('Cordova, 275 (Pza. De Armas De Salaverry)', -8.175000, -78.874000, 'Plaza de Armas de Salaverry - Cordova 275', ruta_ida_id, false, true, true),
    ('Cordova, 422', -8.176000, -78.872000, 'Cordova 422 - Terminal Puerto Salaverry', ruta_ida_id, true, true, true);
END $$;

-- 4. Insertar paradas para la ruta M-20 VUELTA (97 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'ETSESA M-20 - Salaverry → Alto Trujillo (Vuelta)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- Inicio en Puerto de Salaverry
    ('Cordova, 422', -8.176000, -78.872000, 'Cordova 422 - Terminal Inicio Puerto Salaverry', ruta_vuelta_id, true, true, true),
    ('Lambayeque 176', -8.175500, -78.873000, 'Lambayeque 176', ruta_vuelta_id, false, false, true),
    ('Lambayeque 322', -8.175000, -78.874000, 'Lambayeque 322', ruta_vuelta_id, false, false, true),
    ('Trujillo, 684', -8.174000, -78.876000, 'Trujillo 684', ruta_vuelta_id, false, false, true),
    ('Calle Libertad, 699', -8.173000, -78.878000, 'Calle Libertad 699', ruta_vuelta_id, false, false, true),
    ('Calle La Marina, 699', -8.171000, -78.882000, 'Calle La Marina 699', ruta_vuelta_id, false, false, true),
    ('Parada De Bus', -8.170000, -78.884000, 'Parada de Bus', ruta_vuelta_id, false, true, true),
    ('Alfredo Tello, 117', -8.169000, -78.886000, 'Alfredo Tello 117', ruta_vuelta_id, false, false, true),
    ('Salaverry, 2', -8.168000, -78.888000, 'Salaverry 2', ruta_vuelta_id, false, false, true),
    
    -- Zona Salaverry
    ('Avenida Carlos Augusto Salaverry, 715', -8.165000, -78.894000, 'Av. Carlos Augusto Salaverry 715', ruta_vuelta_id, false, false, true),
    ('Avenida Carlos Augusto Salaverry, 419', -8.164000, -78.896000, 'Av. Carlos Augusto Salaverry 419', ruta_vuelta_id, false, true, true),
    ('Calle Santa Catalina, 122', -8.163000, -78.898000, 'Calle Santa Catalina 122', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 380', -8.161000, -78.902000, 'Auxiliar Panamericana Norte 380', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 350', -8.160000, -78.904000, 'Auxiliar Panamericana Norte 350', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 872', -8.158000, -78.908000, 'Auxiliar Panamericana Norte 872', ruta_vuelta_id, false, false, true),
    ('Jiron Coronel Alfonso Ugarte, 399', -8.157000, -78.910000, 'Jr. Coronel Alfonso Ugarte 399', ruta_vuelta_id, false, false, true),
    ('José Galvez 501', -8.156000, -78.912000, 'José Galvez 501', ruta_vuelta_id, false, false, true),
    ('Victor Raúl Haya De La Torre, 114', -8.155000, -78.915000, 'Victor Raúl Haya De La Torre 114', ruta_vuelta_id, false, true, true),
    ('Libertad, 399', -8.154000, -78.917000, 'Libertad 399', ruta_vuelta_id, false, false, true),
    ('Avenida La Marina, 203', -8.153000, -78.920000, 'Av. La Marina 203', ruta_vuelta_id, false, false, true),
    
    -- Auxiliar Panamericana (regreso)
    ('1n, 990', -8.151000, -78.925000, '1n 990', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 555', -8.149000, -78.930000, 'Auxiliar Panamericana Norte 555', ruta_vuelta_id, false, true, true),
    ('Auxiliar Panamericana Norte, 112', -8.147000, -78.935000, 'Auxiliar Panamericana Norte 112', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 3', -8.145000, -78.940000, 'Auxiliar Panamericana Norte 3', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 47', -8.143000, -78.945000, 'Auxiliar Panamericana Norte 47', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 780', -8.141000, -78.950000, 'Auxiliar Panamericana Norte 780', ruta_vuelta_id, false, true, true),
    ('Auxiliar Panamericana Norte, 980', -8.139000, -78.955000, 'Auxiliar Panamericana Norte 980', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 530', -8.137000, -78.960000, 'Auxiliar Panamericana Norte 530', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 320', -8.135500, -78.962500, 'Auxiliar Panamericana Norte 320', ruta_vuelta_id, false, false, true),
    ('Auxiliar Panamericana Norte, 680', -8.135000, -78.965000, 'Auxiliar Panamericana Norte 680', ruta_vuelta_id, false, false, true),
    
    -- La Marina (regreso)
    ('La Marina, 629', -8.126000, -78.996000, 'La Marina 629', ruta_vuelta_id, false, false, true),
    ('La Marina, 1316', -8.125000, -78.998000, 'La Marina 1316', ruta_vuelta_id, false, false, true),
    ('Manco Inca, 112', -8.126000, -78.996000, 'Manco Inca 112', ruta_vuelta_id, false, false, true),
    
    -- América Sur (regreso)
    ('Avenida América Sur, 2368', -8.126000, -78.996000, 'Av. América Sur 2368', ruta_vuelta_id, false, false, true),
    ('Avenida Moche, 831', -8.127500, -78.993000, 'Av. Moche 831', ruta_vuelta_id, false, false, true),
    ('Avenida 28 De Julio, 417', -8.128000, -78.992000, 'Av. 28 De Julio 417', ruta_vuelta_id, false, false, true),
    ('Costa Rica, 24', -8.129000, -78.990000, 'Costa Rica 24', ruta_vuelta_id, false, false, true),
    ('Santa Teresa De Jesús, 579', -8.130000, -78.988000, 'Santa Teresa De Jesús 579', ruta_vuelta_id, false, false, true),
    ('Suiza, 121', -8.131000, -78.986000, 'Suiza 121', ruta_vuelta_id, false, false, true),
    ('Republica Dominicana, 15', -8.132000, -78.984000, 'Republica Dominicana 15', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 917', -8.132500, -78.983000, 'Av. América Sur 917', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3704', -8.133000, -78.982000, 'Av. América Sur 3704', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 3925', -8.134000, -78.980000, 'Av. América Sur 3925', ruta_vuelta_id, false, true, true),
    ('Avenida América Sur, 4196', -8.133500, -78.981000, 'Av. América Sur 4196', ruta_vuelta_id, false, false, true),
    ('Avenida América Sur, 4380', -8.133000, -78.982000, 'Av. América Sur 4380', ruta_vuelta_id, false, false, true),
    
    -- Juan Pablo II (regreso)
    ('Avenida Juan Pablo Ii, 609', -8.108500, -79.039500, 'Av. Juan Pablo II 609', ruta_vuelta_id, false, false, true),
    ('Avenida Juan Pablo Ii, 409', -8.109000, -79.038000, 'Av. Juan Pablo II 409', ruta_vuelta_id, false, false, true),
    ('Avenida Juan Pablo Ii, 215', -8.109500, -79.037500, 'Av. Juan Pablo II 215', ruta_vuelta_id, false, true, true),
    ('Avenida Juan Pablo Ii, 183', -8.110000, -79.037000, 'Av. Juan Pablo II 183', ruta_vuelta_id, false, false, true),
    
    -- Universidad y Roma
    ('Universidad Nacional De Trujillo', -8.112500, -79.035556, 'Entrada Principal UNT', ruta_vuelta_id, false, true, true),
    ('Avenida Roma, 511', -8.111000, -79.034000, 'Av. Roma 511', ruta_vuelta_id, false, false, true),
    ('Avenida Roma, 413', -8.110500, -79.033500, 'Av. Roma 413', ruta_vuelta_id, false, false, true),
    ('Napoles, 179', -8.110000, -79.033000, 'Napoles 179', ruta_vuelta_id, false, false, true),
    
    -- América Norte (regreso)
    ('Avenida América Norte, 2425', -8.109500, -79.036500, 'Av. América Norte 2425', ruta_vuelta_id, false, false, true),
    ('Avenida América Norte, 2333', -8.109000, -79.037000, 'Av. América Norte 2333', ruta_vuelta_id, false, true, true),
    ('Avenida Manuel Vera Enriquez, 139', -8.111000, -79.037000, 'Av. Manuel Vera Enriquez 139', ruta_vuelta_id, false, false, true),
    ('Avenida Manuel Vera Enriquez, 171', -8.110500, -79.036500, 'Av. Manuel Vera Enriquez 171', ruta_vuelta_id, false, false, true),
    ('Avenida España, 1188', -8.112000, -79.038000, 'Av. España 1188', ruta_vuelta_id, false, true, true),
    ('Avenida Miraflores, 288', -8.113000, -79.036000, 'Av. Miraflores 288', ruta_vuelta_id, false, false, true),
    
    -- Túpac Amaru (regreso)
    ('Avenida Túpac Amaru, 358', -8.128000, -79.024000, 'Av. Túpac Amaru 358', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 588', -8.126000, -79.028000, 'Av. Túpac Amaru 588', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 778', -8.125000, -79.030000, 'Av. Túpac Amaru 778', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 916', -8.123000, -79.034000, 'Av. Túpac Amaru 916', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1002', -8.122000, -79.036000, 'Av. Túpac Amaru 1002', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1230', -8.121000, -79.038000, 'Av. Túpac Amaru 1230', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1302', -8.120000, -79.040000, 'Av. Túpac Amaru 1302', ruta_vuelta_id, false, false, true),
    ('Avenida Túpac Amaru, 1520', -8.119000, -79.042000, 'Av. Túpac Amaru 1520', ruta_vuelta_id, false, true, true),
    ('Avenida Túpac Amaru, 1750', -8.118000, -79.044000, 'Av. Túpac Amaru 1750', ruta_vuelta_id, false, false, true),
    
    -- Tahuantinsuyo (regreso)
    ('Avenida Tahuantinsuyo, 874', -8.117000, -79.046000, 'Av. Tahuantinsuyo 874', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1080', -8.116000, -79.048000, 'Av. Tahuantinsuyo 1080', ruta_vuelta_id, false, false, true),
    ('Avenida Tahuantinsuyo, 1280', -8.115000, -79.050000, 'Av. Tahuantinsuyo 1280', ruta_vuelta_id, false, true, true),
    
    -- El Porvenir (regreso)
    ('22 De Febrero, 1297', -8.098000, -79.020000, '22 De Febrero 1297', ruta_vuelta_id, false, false, true),
    ('Blanco Encalada, 1288', -8.112000, -79.034000, 'Blanco Encalada 1288', ruta_vuelta_id, false, false, true),
    ('Blanco Encalada, 1458', -8.111000, -79.033000, 'Blanco Encalada 1458', ruta_vuelta_id, false, false, true),
    ('Calle Juan Castelli, 1297', -8.110000, -79.032000, 'Calle Juan Castelli 1297', ruta_vuelta_id, false, false, true),
    ('Alexander Pettion, 1291', -8.109000, -79.031000, 'Alexander Pettion 1291', ruta_vuelta_id, false, false, true),
    ('Santa Rosa 1021', -8.108000, -79.030000, 'Santa Rosa 1021', ruta_vuelta_id, false, false, true),
    ('Los Ángeles 917', -8.107000, -79.029000, 'Los Ángeles 917', ruta_vuelta_id, false, false, true),
    ('3 De Octubre 2020', -8.106000, -79.028000, '3 De Octubre 2020', ruta_vuelta_id, false, false, true),
    ('25 De Diciembre 1911', -8.105000, -79.027000, '25 De Diciembre 1911', ruta_vuelta_id, false, false, true),
    ('Alfonso Ugarte 2212', -8.104000, -79.026000, 'Alfonso Ugarte 2212', ruta_vuelta_id, false, false, true),
    ('Alfonso Ugarte 1807', -8.103000, -79.025000, 'Alfonso Ugarte 1807', ruta_vuelta_id, false, false, true),
    ('Alfonso Ugarte 1741', -8.102500, -79.024500, 'Alfonso Ugarte 1741', ruta_vuelta_id, false, false, true),
    
    -- Alto Trujillo (final)
    ('Calle 5 De Noviembre, 1448', -8.101000, -79.023000, 'Calle 5 De Noviembre 1448', ruta_vuelta_id, false, false, true),
    ('Calle 5 De Noviembre, 1662', -8.100000, -79.022000, 'Calle 5 De Noviembre 1662', ruta_vuelta_id, false, false, true),
    ('5 De Noviembre, 1845', -8.099000, -79.021000, '5 De Noviembre 1845', ruta_vuelta_id, false, false, true),
    ('5 De Noviembre, 2030', -8.098000, -79.020000, '5 De Noviembre 2030', ruta_vuelta_id, false, false, true),
    ('17 De Diciembre 2195', -8.097000, -79.019000, '17 De Diciembre 2195', ruta_vuelta_id, false, false, true),
    ('Calle 12 De Noviembre / Ave. Los Laureles', -8.096000, -79.018000, 'Calle 12 De Noviembre con Av. Los Laureles', ruta_vuelta_id, false, false, true),
    ('Calle 12 De Noviembre / Ave. Las Magnolias', -8.095000, -79.017000, 'Calle 12 De Noviembre con Av. Las Magnolias', ruta_vuelta_id, false, true, true),
    ('Calle 12 De Noviembre / Ave. Uno', -8.094000, -79.016000, 'Calle 12 De Noviembre con Av. Uno', ruta_vuelta_id, false, false, true),
    ('Ave. Albania / Calle 5', -8.093500, -79.015500, 'Av. Albania con Calle 5', ruta_vuelta_id, false, false, true),
    ('Ave. Albania / Calle 2', -8.093000, -79.015000, 'Av. Albania con Calle 2', ruta_vuelta_id, false, false, true),
    ('Ave. 12 De Noviembre/Ave. Dinamarca', -8.092778, -79.014722, 'Av. 12 De Noviembre con Av. Dinamarca - Terminal Final', ruta_vuelta_id, true, true, true);
END $$;



--------------------------------------------------------------------------------------------------------------------------------------------------------------

-- ============================================
-- RUTA C-01: ETSEMUNGISA (LA B)
-- Huanchaco - Trujillo
-- Tarifa: S/ 2.00
-- ACTUALIZADO con columna 'active' en bus_stops
-- ============================================

-- 1. Insertar las rutas de transporte C-01 (IDA y VUELTA)
INSERT INTO transport_routes (name, description, coordinates, distance_km, estimated_duration_min, active) VALUES
(
    'C-01 Nuevos Girasoles - Huanchaco → Trujillo (Ida)',
    'Ruta C-01 La B: Huanchaco - Centro de Trujillo. Recorrido desde Huanchaco por Av. Miguel Grau, Óvalo Mochica, Av. España, América Sur hasta 5 de Abril. 20.21 km con 59 paradas',
    '[
        [-79.128889, -8.073333],
        [-79.120000, -8.078000],
        [-79.110000, -8.085000],
        [-79.100000, -8.092000],
        [-79.090000, -8.098000],
        [-79.080000, -8.103000],
        [-79.070000, -8.107000],
        [-79.060000, -8.110000],
        [-79.050000, -8.112000],
        [-79.040000, -8.114000],
        [-79.030000, -8.115000],
        [-79.020000, -8.117000],
        [-79.010000, -8.119000],
        [-79.000000, -8.120000],
        [-78.990000, -8.122000],
        [-78.980000, -8.125000]
    ]'::jsonb,
    20.21,
    55,
    true
),
(
    'C-01 Nuevos Girasoles - Trujillo → Huanchaco (Vuelta)',
    'Ruta C-01 La B (vuelta): Centro de Trujillo - Huanchaco. Retorno desde 5 de Abril por América Sur, España, Óvalo Mochica hasta Huanchaco. 20.02 km con 60 paradas',
    '[
        [-78.980000, -8.125000],
        [-78.990000, -8.122000],
        [-79.000000, -8.120000],
        [-79.010000, -8.119000],
        [-79.020000, -8.117000],
        [-79.030000, -8.115000],
        [-79.040000, -8.114000],
        [-79.050000, -8.112000],
        [-79.060000, -8.110000],
        [-79.070000, -8.107000],
        [-79.080000, -8.103000],
        [-79.090000, -8.098000],
        [-79.100000, -8.092000],
        [-79.110000, -8.085000],
        [-79.120000, -8.078000],
        [-79.128889, -8.073333]
    ]'::jsonb,
    20.02,
    55,
    true
);

-- 2. Insertar la empresa ETSEMUNGISA (Nuevos Girasoles)
DO $$
DECLARE
    ruta_ida_id UUID;
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'C-01 Nuevos Girasoles - Huanchaco → Trujillo (Ida)' LIMIT 1;
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'C-01 Nuevos Girasoles - Trujillo → Huanchaco (Vuelta)' LIMIT 1;

    INSERT INTO transport_companies (route_id, name, route_name, frequency_min, fare, phone, email, reliability_score, active) VALUES
    (ruta_ida_id, 'Empresa de Transportes y Servicios Múltiples Nuevos Girasoles S.A.', 'C-01 La B: Huanchaco - Trujillo (Ida)', 12, 2.00, '+51 44 234567', 'contacto@girasoles.com.pe', 0.82, true),
    (ruta_vuelta_id, 'Empresa de Transportes y Servicios Múltiples Nuevos Girasoles S.A.', 'C-01 La B: Trujillo - Huanchaco (Vuelta)', 12, 2.00, '+51 44 234567', 'contacto@girasoles.com.pe', 0.82, true);
END $$;

-- 3. Insertar paradas para la ruta C-01 IDA (59 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_ida_id UUID;
BEGIN
    SELECT id INTO ruta_ida_id FROM transport_routes WHERE name = 'C-01 Nuevos Girasoles - Huanchaco → Trujillo (Ida)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- INICIO: Huanchaco
    ('Terminal Huanchaco', -8.073333, -79.128889, 'Avenida Miguel Grau - Terminal Huanchaco', ruta_ida_id, true, true, true),
    ('Huanchaco Playa', -8.074000, -79.127000, 'Av. Miguel Grau frente a la playa', ruta_ida_id, false, true, true),
    ('Av. Miguel Grau 450', -8.075000, -79.125000, 'Av. Miguel Grau 450', ruta_ida_id, false, false, true),
    ('Av. Miguel Grau / Av. La Rivera', -8.076000, -79.122000, 'Av. Miguel Grau con Av. La Rivera', ruta_ida_id, false, true, true),
    ('Av. Miguel Grau 880', -8.077000, -79.120000, 'Av. Miguel Grau 880', ruta_ida_id, false, false, true),
    
    -- Zona José Gabriel Condorcanqui
    ('Av. José Gabriel Condorcanqui 1200', -8.080000, -79.115000, 'Av. José Gabriel Condorcanqui 1200', ruta_ida_id, false, false, true),
    ('Av. Condorcanqui / Miramar', -8.082000, -79.110000, 'Av. Condorcanqui con Miramar', ruta_ida_id, false, true, true),
    ('Av. Condorcanqui 1850', -8.085000, -79.105000, 'Av. Condorcanqui 1850', ruta_ida_id, false, false, true),
    ('Óvalo Mochica', -8.090000, -79.100000, 'Óvalo Mochica - Cruce Principal', ruta_ida_id, false, true, true),
    
    -- Av. Nicolás de Piérola
    ('Av. Nicolás de Piérola 520', -8.092000, -79.095000, 'Av. Nicolás de Piérola 520', ruta_ida_id, false, false, true),
    ('Av. Piérola / Calle Los Pinos', -8.094000, -79.090000, 'Av. Piérola con Los Pinos', ruta_ida_id, false, false, true),
    ('Av. Piérola 1250', -8.096000, -79.085000, 'Av. Nicolás de Piérola 1250', ruta_ida_id, false, false, true),
    
    -- Calle Nápoles / Av. Roma
    ('Calle Nápoles 345', -8.098000, -79.080000, 'Calle Nápoles 345', ruta_ida_id, false, false, true),
    ('Av. Roma 280', -8.100000, -79.075000, 'Av. Roma 280', ruta_ida_id, false, true, true),
    ('Av. Roma / Av. Larco', -8.102000, -79.070000, 'Av. Roma con Av. Larco', ruta_ida_id, false, false, true),
    
    -- Av. Jesús de Nazareth
    ('Av. Jesús de Nazareth 150', -8.104000, -79.065000, 'Av. Jesús de Nazareth 150', ruta_ida_id, false, false, true),
    ('Hospital Belén', -8.106000, -79.060000, 'Hospital Belén de Trujillo', ruta_ida_id, false, true, true),
    ('Av. Jesús de Nazareth 550', -8.108000, -79.055000, 'Av. Jesús de Nazareth 550', ruta_ida_id, false, false, true),
    
    -- Av. España (zona central)
    ('Av. España 850', -8.110000, -79.050000, 'Av. España 850', ruta_ida_id, false, true, true),
    ('Av. España / Jr. Pizarro', -8.111000, -79.045000, 'Av. España con Jr. Pizarro', ruta_ida_id, false, true, true),
    ('Plaza de Armas', -8.111667, -79.029167, 'Plaza de Armas de Trujillo', ruta_ida_id, false, true, true),
    ('Av. España / Jr. Independencia', -8.112000, -79.040000, 'Av. España con Jr. Independencia', ruta_ida_id, false, false, true),
    
    -- Av. 28 de Julio
    ('Av. 28 de Julio 320', -8.113000, -79.035000, 'Av. 28 de Julio 320', ruta_ida_id, false, false, true),
    ('Av. 28 de Julio / Moche', -8.114000, -79.030000, 'Av. 28 de Julio con Moche', ruta_ida_id, false, true, true),
    ('Av. 28 de Julio 780', -8.115000, -79.025000, 'Av. 28 de Julio 780', ruta_ida_id, false, false, true),
    
    -- Av. Costa Rica
    ('Av. Costa Rica 210', -8.116000, -79.020000, 'Av. Costa Rica 210', ruta_ida_id, false, false, true),
    ('Av. Costa Rica / Venezuela', -8.117000, -79.015000, 'Av. Costa Rica con Venezuela', ruta_ida_id, false, false, true),
    
    -- Av. América Sur (Zona Sur)
    ('Av. América Sur 1250', -8.118000, -79.010000, 'Av. América Sur 1250', ruta_ida_id, false, true, true),
    ('Plaza Miguel Grau', -8.119000, -79.005000, 'Plaza Miguel Grau', ruta_ida_id, false, true, true),
    ('Av. América Sur 1850', -8.120000, -79.000000, 'Av. América Sur 1850', ruta_ida_id, false, false, true),
    ('Av. América Sur / Larco', -8.121000, -78.995000, 'Av. América Sur con Av. Larco', ruta_ida_id, false, true, true),
    ('Mall Aventura Plaza', -8.122000, -78.990000, 'Mall Aventura Plaza - Av. América Oeste', ruta_ida_id, false, true, true),
    
    -- Av. Ricardo Palma
    ('Av. Ricardo Palma 450', -8.123000, -78.985000, 'Av. Ricardo Palma 450', ruta_ida_id, false, false, true),
    ('Av. Ricardo Palma / Vallejo', -8.124000, -78.982000, 'Av. Ricardo Palma con Vallejo', ruta_ida_id, false, false, true),
    
    -- Calle Víctor Andrés Belaúnde
    ('Víctor A. Belaúnde 280', -8.125000, -78.980000, 'Víctor Andrés Belaúnde 280', ruta_ida_id, false, false, true),
    ('Belaúnde / Toribio Rodríguez', -8.126000, -78.978000, 'Belaúnde con Toribio Rodríguez', ruta_ida_id, false, false, true),
    
    -- Calle Toribio Rodríguez de Mendoza
    ('Toribio R. Mendoza 520', -8.127000, -78.976000, 'Toribio Rodríguez de Mendoza 520', ruta_ida_id, false, false, true),
    
    -- Av. Blas Pascal
    ('Av. Blas Pascal 340', -8.128000, -78.974000, 'Av. Blas Pascal 340', ruta_ida_id, false, false, true),
    ('Av. Blas Pascal / Rafael Sanzio', -8.129000, -78.972000, 'Av. Blas Pascal con Rafael Sanzio', ruta_ida_id, false, false, true),
    
    -- Calle Rafael Sanzio
    ('Rafael Sanzio 420', -8.130000, -78.970000, 'Rafael Sanzio 420', ruta_ida_id, false, false, true),
    
    -- Calle Santiago Rosales
    ('Santiago Rosales 310', -8.131000, -78.968000, 'Santiago Rosales 310', ruta_ida_id, false, false, true),
    ('Santiago Rosales / Juan de Corral', -8.132000, -78.966000, 'Santiago Rosales con Juan de Corral', ruta_ida_id, false, false, true),
    
    -- Calle Juan de Corral
    ('Juan de Corral 230', -8.133000, -78.964000, 'Juan de Corral 230', ruta_ida_id, false, false, true),
    
    -- Regreso a Santiago Rosales
    ('Santiago Rosales 580', -8.134000, -78.962000, 'Santiago Rosales 580', ruta_ida_id, false, false, true),
    
    -- Calle Teófilo Castillo
    ('Teófilo Castillo 410', -8.135000, -78.960000, 'Teófilo Castillo 410', ruta_ida_id, false, false, true),
    ('Teófilo Castillo / Villareal', -8.136000, -78.958000, 'Teófilo Castillo con Villareal', ruta_ida_id, false, true, true),
    
    -- Av. Federico Villareal
    ('Av. Federico Villareal 720', -8.137000, -78.956000, 'Av. Federico Villareal 720', ruta_ida_id, false, false, true),
    ('Av. Villareal / Industrial', -8.138000, -78.954000, 'Av. Villareal con Industrial', ruta_ida_id, false, false, true),
    ('Av. Federico Villareal 1150', -8.139000, -78.952000, 'Av. Federico Villareal 1150', ruta_ida_id, false, false, true),
    
    -- Av. 5 de Abril (Zona Industrial)
    ('Av. 5 de Abril 580', -8.140000, -78.950000, 'Av. 5 de Abril 580', ruta_ida_id, false, false, true),
    ('Av. 5 de Abril / Mochica', -8.141000, -78.948000, 'Av. 5 de Abril con Mochica', ruta_ida_id, false, true, true),
    ('Av. 5 de Abril 920', -8.142000, -78.946000, 'Av. 5 de Abril 920', ruta_ida_id, false, false, true),
    ('Av. 5 de Abril 1180', -8.143000, -78.944000, 'Av. 5 de Abril 1180', ruta_ida_id, false, false, true),
    ('Terminal 5 de Abril', -8.144000, -78.942000, 'Av. 5 de Abril - Terminal Final', ruta_ida_id, true, true, true);
END $$;

-- 4. Insertar paradas para la ruta C-01 VUELTA (60 paradas CON COLUMNA 'active')
DO $$
DECLARE
    ruta_vuelta_id UUID;
BEGIN
    SELECT id INTO ruta_vuelta_id FROM transport_routes WHERE name = 'C-01 Nuevos Girasoles - Trujillo → Huanchaco (Vuelta)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter, active) VALUES
    -- INICIO: Terminal 5 de Abril
    ('Terminal 5 de Abril', -8.144000, -78.942000, 'Av. 5 de Abril - Terminal Inicio', ruta_vuelta_id, true, true, true),
    ('Av. 5 de Abril 1080', -8.143000, -78.944000, 'Av. 5 de Abril 1080', ruta_vuelta_id, false, false, true),
    ('Av. 5 de Abril / Industrial', -8.142000, -78.946000, 'Av. 5 de Abril con Industrial', ruta_vuelta_id, false, false, true),
    ('Av. 5 de Abril 480', -8.141000, -78.948000, 'Av. 5 de Abril 480', ruta_vuelta_id, false, true, true),
    
    -- Av. Federico Villareal (vuelta)
    ('Av. Federico Villareal 1250', -8.139000, -78.952000, 'Av. Federico Villareal 1250', ruta_vuelta_id, false, false, true),
    ('Av. Villareal / Castillo', -8.138000, -78.954000, 'Av. Villareal con Castillo', ruta_vuelta_id, false, false, true),
    ('Av. Federico Villareal 620', -8.137000, -78.956000, 'Av. Federico Villareal 620', ruta_vuelta_id, false, false, true),
    
    -- Teófilo Castillo (vuelta)
    ('Teófilo Castillo 380', -8.136000, -78.958000, 'Teófilo Castillo 380', ruta_vuelta_id, false, true, true),
    ('Teófilo Castillo / Rosales', -8.135000, -78.960000, 'Teófilo Castillo con Rosales', ruta_vuelta_id, false, false, true),
    
    -- Santiago Rosales (vuelta)
    ('Santiago Rosales 520', -8.134000, -78.962000, 'Santiago Rosales 520', ruta_vuelta_id, false, false, true),
    ('Santiago Rosales / Corral', -8.133000, -78.964000, 'Santiago Rosales con Corral', ruta_vuelta_id, false, false, true),
    
    -- Juan de Corral (vuelta)
    ('Juan de Corral 180', -8.132000, -78.966000, 'Juan de Corral 180', ruta_vuelta_id, false, false, true),
    
    -- Santiago Rosales nuevamente
    ('Santiago Rosales 280', -8.131000, -78.968000, 'Santiago Rosales 280', ruta_vuelta_id, false, false, true),
    
    -- Rafael Sanzio (vuelta)
    ('Rafael Sanzio 350', -8.130000, -78.970000, 'Rafael Sanzio 350', ruta_vuelta_id, false, false, true),
    ('Rafael Sanzio / Pascal', -8.129000, -78.972000, 'Rafael Sanzio con Pascal', ruta_vuelta_id, false, false, true),
    
    -- Av. Ricardo Palma (vuelta)
    ('Av. Ricardo Palma 850', -8.124000, -78.982000, 'Av. Ricardo Palma 850', ruta_vuelta_id, false, false, true),
    ('Av. Ricardo Palma / América', -8.123000, -78.985000, 'Av. Ricardo Palma con América', ruta_vuelta_id, false, true, true),
    
    -- Av. América Sur (vuelta hacia centro)
    ('Mall Aventura Plaza', -8.122000, -78.990000, 'Mall Aventura Plaza', ruta_vuelta_id, false, true, true),
    ('Av. América Sur / Larco', -8.121000, -78.995000, 'Av. América Sur con Larco', ruta_vuelta_id, false, false, true),
    ('Av. América Sur 1750', -8.120000, -79.000000, 'Av. América Sur 1750', ruta_vuelta_id, false, false, true),
    ('Plaza Miguel Grau', -8.119000, -79.005000, 'Plaza Miguel Grau', ruta_vuelta_id, false, true, true),
    ('Av. América Sur 1150', -8.118000, -79.010000, 'Av. América Sur 1150', ruta_vuelta_id, false, false, true),
    
    -- Av. Costa Rica (vuelta)
    ('Av. Costa Rica / Brasil', -8.117000, -79.015000, 'Av. Costa Rica con Brasil', ruta_vuelta_id, false, false, true),
    ('Av. Costa Rica 180', -8.116000, -79.020000, 'Av. Costa Rica 180', ruta_vuelta_id, false, false, true),
    
    -- Av. 29 de Diciembre (ruta alternativa de vuelta)
    ('Av. 29 de Diciembre 520', -8.115000, -79.025000, 'Av. 29 de Diciembre 520', ruta_vuelta_id, false, false, true),
    ('Av. 29 de Diciembre / Bolívar', -8.114000, -79.030000, 'Av. 29 de Diciembre con Bolívar', ruta_vuelta_id, false, false, true),
    
    -- Calle Panamá
    ('Calle Panamá 280', -8.113000, -79.035000, 'Calle Panamá 280', ruta_vuelta_id, false, false, true),
    ('Panamá / España', -8.112500, -79.037000, 'Panamá con España', ruta_vuelta_id, false, false, true),
    
    -- Av. España (vuelta)
    ('Av. España / Independencia', -8.112000, -79.040000, 'Av. España con Independencia', ruta_vuelta_id, false, true, true),
    ('Plaza de Armas', -8.111667, -79.029167, 'Plaza de Armas de Trujillo', ruta_vuelta_id, false, true, true),
    ('Av. España 750', -8.111000, -79.045000, 'Av. España 750', ruta_vuelta_id, false, false, true),
    
    -- Av. Pedro Muñiz
    ('Av. Pedro Muñiz 420', -8.110000, -79.050000, 'Av. Pedro Muñiz 420', ruta_vuelta_id, false, false, true),
    ('Av. Pedro Muñiz / Hospital', -8.109000, -79.053000, 'Av. Pedro Muñiz con Hospital', ruta_vuelta_id, false, true, true),
    
    -- Calle Nápoles (vuelta)
    ('Calle Nápoles 280', -8.108000, -79.055000, 'Calle Nápoles 280', ruta_vuelta_id, false, false, true),
    ('Nápoles / Piérola', -8.107000, -79.058000, 'Nápoles con Piérola', ruta_vuelta_id, false, false, true),
    
    -- Av. Nicolás de Piérola (vuelta)
    ('Av. Nicolás de Piérola 1180', -8.106000, -79.060000, 'Av. Nicolás de Piérola 1180', ruta_vuelta_id, false, false, true),
    ('Av. Piérola / Los Jardines', -8.104000, -79.065000, 'Av. Piérola con Los Jardines', ruta_vuelta_id, false, false, true),
    ('Av. Piérola 450', -8.102000, -79.070000, 'Av. Nicolás de Piérola 450', ruta_vuelta_id, false, false, true),
    
    -- Óvalo Mochica (vuelta)
    ('Óvalo Mochica', -8.090000, -79.100000, 'Óvalo Mochica', ruta_vuelta_id, false, true, true),
    
    -- Av. José Gabriel Condorcanqui (vuelta hacia Huanchaco)
    ('Av. Condorcanqui 1750', -8.085000, -79.105000, 'Av. Condorcanqui 1750', ruta_vuelta_id, false, false, true),
    ('Av. Condorcanqui / Alameda', -8.082000, -79.110000, 'Av. Condorcanqui con Alameda', ruta_vuelta_id, false, true, true),
    ('Av. Condorcanqui 1080', -8.080000, -79.115000, 'Av. Condorcanqui 1080', ruta_vuelta_id, false, false, true),
    
    -- Av. Miguel Grau (regreso a Huanchaco)
    ('Av. Miguel Grau 820', -8.077000, -79.120000, 'Av. Miguel Grau 820', ruta_vuelta_id, false, false, true),
    ('Av. Miguel Grau / Rivera', -8.076000, -79.122000, 'Av. Miguel Grau con Rivera', ruta_vuelta_id, false, true, true),
    ('Av. Miguel Grau 380', -8.075000, -79.125000, 'Av. Miguel Grau 380', ruta_vuelta_id, false, false, true),
    ('Huanchaco Playa', -8.074000, -79.127000, 'Av. Miguel Grau frente a playa', ruta_vuelta_id, false, true, true),
    ('Terminal Huanchaco', -8.073333, -79.128889, 'Terminal Huanchaco - Av. Miguel Grau', ruta_vuelta_id, true, true, true);
END $$;

---------------------------------------------------------------------------------------------------------------------------------

-- ============================================
-- RUTA ESPECÍFICA: UNT → MALL AVENTURA PLAZA
-- Ruta Directa C-01 "La B" Simplificada
-- ============================================

-- 1. Insertar la ruta de transporte UNT → Mall Aventura
INSERT INTO transport_routes (name, description, coordinates, distance_km, estimated_duration_min, active) VALUES
(
    'C-01 UNT - Mall Aventura Plaza (Directo)',
    'Ruta C-01 La B: Desde Universidad Nacional de Trujillo hasta Mall Aventura Plaza. Recorrido directo por Av. Juan Pablo II, Av. América Sur. Ruta corta de 5.2 km',
    '[
        {"lat": -8.112500, "lng": -79.035556},
        {"lat": -8.113000, "lng": -79.035000},
        {"lat": -8.114000, "lng": -79.030000},
        {"lat": -8.115000, "lng": -79.025000},
        {"lat": -8.116000, "lng": -79.020000},
        {"lat": -8.117000, "lng": -79.015000},
        {"lat": -8.118000, "lng": -79.010000},
        {"lat": -8.119000, "lng": -79.005000},
        {"lat": -8.120000, "lng": -79.000000},
        {"lat": -8.121000, "lng": -78.995000},
        {"lat": -8.122000, "lng": -78.990000}
    ]'::jsonb,
    5.2,
    18,
    true
);

-- 2. Insertar la empresa de transporte
DO $$
DECLARE
    ruta_id UUID;
BEGIN
    SELECT id INTO ruta_id FROM transport_routes 
    WHERE name = 'C-01 UNT - Mall Aventura Plaza (Directo)' LIMIT 1;

    INSERT INTO transport_companies (route_id, name, route_name, frequency_min, fare, phone, email, reliability_score, active) VALUES
    (ruta_id, 'Empresa de Transportes y Servicios Múltiples Nuevos Girasoles S.A.', 'C-01 La B: UNT - Mall Aventura', 10, 2.00, '+51 44 234567', 'contacto@girasoles.com.pe', 0.92, true);
END $$;

-- 3. Insertar las paradas de bus (UNT → Mall Aventura)
DO $$
DECLARE
    ruta_id UUID;
BEGIN
    SELECT id INTO ruta_id FROM transport_routes 
    WHERE name = 'C-01 UNT - Mall Aventura Plaza (Directo)' LIMIT 1;

    INSERT INTO bus_stops (name, latitude, longitude, address, route_id, is_terminal, has_shelter) VALUES
    -- Parada 1: ORIGEN - Universidad Nacional de Trujillo
    ('Universidad Nacional de Trujillo', -8.112500, -79.035556, 'Entrada Principal UNT - Av. Juan Pablo II', ruta_id, true, true),
    
    -- Parada 2: Av. Juan Pablo II
    ('Av. Juan Pablo II / Av. América', -8.113000, -79.035000, 'Av. Juan Pablo II con Av. América Norte', ruta_id, false, true),
    
    -- Parada 3: Hospital Regional
    ('Hospital Regional de Trujillo', -8.114000, -79.030000, 'Av. Mansiche - Hospital Regional', ruta_id, false, true),
    
    -- Parada 4: Av. América Norte
    ('Av. América Norte 2200', -8.115000, -79.025000, 'Av. América Norte 2200', ruta_id, false, true),
    
    -- Parada 5: Óvalo Grau
    ('Óvalo Grau', -8.116000, -79.020000, 'Óvalo Miguel Grau - Cruce América', ruta_id, false, true),
    
    -- Parada 6: Av. 28 de Julio
    ('Av. 28 de Julio / América', -8.117000, -79.015000, 'Av. 28 de Julio con América Sur', ruta_id, false, false),
    
    -- Parada 7: Av. Costa Rica
    ('Av. Costa Rica / América Sur', -8.118000, -79.010000, 'Av. Costa Rica con América Sur', ruta_id, false, true),
    
    -- Parada 8: Plaza Miguel Grau
    ('Plaza Miguel Grau', -8.119000, -79.005000, 'Plaza Miguel Grau - Av. América Sur', ruta_id, false, true),
    
    -- Parada 9: Av. América Sur 1850
    ('Av. América Sur 1850', -8.120000, -79.000000, 'Av. América Sur 1850', ruta_id, false, false),
    
    -- Parada 10: Av. Larco / América
    ('Av. Larco / América Sur', -8.121000, -78.995000, 'Av. Larco con Av. América Sur', ruta_id, false, true),
    
    -- Parada 11: DESTINO - Mall Aventura Plaza
    ('Mall Aventura Plaza', -8.122000, -78.990000, 'Mall Aventura Plaza - Av. América Oeste 750', ruta_id, true, true);
END $$;



