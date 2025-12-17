-- ============================================
-- SCHEMA PARA GEO-GUÍA DE TRANSPORTE PÚBLICO
-- Base de datos: Supabase (PostgreSQL)
-- ============================================

-- Tabla de rutas de transporte
CREATE TABLE transport_routes (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    coordinates JSONB NOT NULL, -- Array de {lat, lng}
    distance_km DECIMAL(10, 2),
    estimated_duration_min INTEGER,
    active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índice para búsquedas
CREATE INDEX idx_routes_active ON transport_routes(active);

-- Tabla de empresas de transporte
CREATE TABLE transport_companies (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    route_id UUID REFERENCES transport_routes(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    route_name VARCHAR(255),
    frequency_min INTEGER DEFAULT 10, -- Frecuencia en minutos
    fare DECIMAL(5,2) DEFAULT 1.50,
    phone VARCHAR(20),
    email VARCHAR(255),
    reliability_score DECIMAL(3,2) DEFAULT 0.75, -- 0 a 1
    active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para búsquedas eficientes
CREATE INDEX idx_companies_route ON transport_companies(route_id);
CREATE INDEX idx_companies_active ON transport_companies(active);

-- Tabla de paradas de bus
-- Tabla de paradas de bus
CREATE TABLE bus_stops (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    address TEXT,
    route_id UUID REFERENCES transport_routes(id) ON DELETE SET NULL,
    is_terminal BOOLEAN DEFAULT false,
    has_shelter BOOLEAN DEFAULT false,
    active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices geoespaciales
CREATE INDEX idx_stops_location ON bus_stops(latitude, longitude);
CREATE INDEX idx_stops_route ON bus_stops(route_id);
CREATE INDEX idx_stops_active ON bus_stops(active);

-- Tabla de solicitudes de ruta (historial)
CREATE TABLE route_requests (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    origin_lat DECIMAL(10, 8) NOT NULL,
    origin_lng DECIMAL(11, 8) NOT NULL,
    destination_name VARCHAR(255) NOT NULL,
    destination_lat DECIMAL(10, 8),
    destination_lng DECIMAL(11, 8),
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_ip VARCHAR(45),
    user_agent TEXT,
    session_id VARCHAR(100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para análisis
CREATE INDEX idx_requests_timestamp ON route_requests(timestamp);
CREATE INDEX idx_requests_destination ON route_requests(destination_name);

-- Crear tabla actualizada
CREATE TABLE route_results (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    request_id UUID REFERENCES route_requests(id) ON DELETE CASCADE,
    
    -- Coordenadas
    origin_lat DECIMAL(10, 8) NOT NULL,
    origin_lng DECIMAL(11, 8) NOT NULL,
    destination_lat DECIMAL(10, 8),  -- Ahora acepta NULL
    destination_lng DECIMAL(11, 8),  -- Ahora acepta NULL
    boarding_lat DECIMAL(10, 8) NOT NULL,
    boarding_lng DECIMAL(11, 8) NOT NULL,
    
    -- Métricas de la ruta
    distance_km DECIMAL(10, 2),
    estimated_time_min INTEGER,
    estimated_fare DECIMAL(5, 2),
    confidence_score DECIMAL(3, 2) CHECK (confidence_score >= 0 AND confidence_score <= 1),
    
    -- Referencias
    selected_route_id UUID REFERENCES transport_routes(id) ON DELETE SET NULL,
    
    -- 🌟 CAMPOS NUEVOS
    walking_route_coordinates JSONB,  -- Array de coordenadas para dibujar ruta
    mapbox_distance_m DECIMAL(10, 2), -- Distancia real de Mapbox
    mapbox_duration_s DECIMAL(10, 2), -- Duración real de Mapbox
    
    -- Timestamps
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para optimización
CREATE INDEX idx_route_results_request ON route_results(request_id);
CREATE INDEX idx_route_results_route ON route_results(selected_route_id);
CREATE INDEX idx_route_results_created ON route_results(created_at DESC);

-- Índice para búsquedas por fecha
CREATE INDEX idx_route_results_timestamp ON route_results(timestamp DESC);


-- Tabla de reportes generados
CREATE TABLE generated_reports (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    route_result_id UUID REFERENCES route_results(id),
    destination VARCHAR(255),
    report_type VARCHAR(50) DEFAULT 'pdf', -- pdf, json, etc
    file_size_kb INTEGER,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índice para auditoría
CREATE INDEX idx_reports_timestamp ON generated_reports(timestamp);

-- Tabla de eventos de n8n (logging de integraciones)
CREATE TABLE n8n_events (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    event_type VARCHAR(100) NOT NULL, -- route_calculated, report_generated, etc
    payload JSONB NOT NULL,
    status VARCHAR(50) DEFAULT 'success', -- success, error, pending
    error_message TEXT,
    processing_time_ms INTEGER,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para monitoreo
CREATE INDEX idx_events_type ON n8n_events(event_type);
CREATE INDEX idx_events_status ON n8n_events(status);
CREATE INDEX idx_events_timestamp ON n8n_events(timestamp);

-- Tabla de análisis estadísticos
CREATE TABLE route_analytics (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    date DATE NOT NULL,
    total_requests INTEGER DEFAULT 0,
    total_successful_routes INTEGER DEFAULT 0,
    avg_distance_km DECIMAL(10, 2),
    avg_estimated_time_min DECIMAL(10, 2),
    avg_fare DECIMAL(5, 2),
    most_popular_destination VARCHAR(255),
    peak_hour INTEGER, -- 0-23
    unique_users INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(date)
);

-- Índice para consultas de análisis
CREATE INDEX idx_analytics_date ON route_analytics(date);

-- Tabla de feedback de usuarios
CREATE TABLE user_feedback (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    route_result_id UUID REFERENCES route_results(id),
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    was_route_accurate BOOLEAN,
    actual_fare DECIMAL(5, 2),
    actual_time_min INTEGER,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índice para análisis de satisfacción
CREATE INDEX idx_feedback_rating ON user_feedback(rating);
CREATE INDEX idx_feedback_route ON user_feedback(route_result_id);
