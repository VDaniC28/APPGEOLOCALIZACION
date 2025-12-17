from flask import Flask, request, jsonify
from flask_cors import CORS
from dotenv import load_dotenv
import os
from uuid import uuid4
# ✅ CARGAR VARIABLES DE ENTORNO
load_dotenv()

import requests
import json
from datetime import datetime, timedelta
import logging
from typing import Dict, List, Optional
import uuid
import math
from weasyprint import HTML, CSS
from jinja2 import Template
import base64
from io import BytesIO
import numpy as np
from typing import Dict
import altair as alt

# Configuración de logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = Flask(__name__)
CORS(app)

# Configuración
class Config:
    SUPABASE_URL = os.getenv('SUPABASE_URL')
    SUPABASE_KEY = os.getenv('SUPABASE_KEY')
    GEMINI_API_KEY = os.getenv('GEMINI_API_KEY')
    # Webhooks de N8N en producción
    N8N_WEBHOOK_URL = os.getenv('N8N_WEBHOOK_URL', 
        'https://luis06-28.app.n8n.cloud/webhook/webhook/route-calculation')
    N8N_REPORT_URL = os.getenv('N8N_REPORT_URL', 
        'https://locopro0628.app.n8n.cloud/webhook/webhook/generate-report')
    MAPBOX_ACCESS_TOKEN = os.getenv('MAPBOX_ACCESS_TOKEN')

app.config.from_object(Config)

class SupabaseClient:
    def __init__(self, url: str, key: str):
        self.url = url
        self.headers = {
            'apikey': key,
            'Authorization': f'Bearer {key}',
            'Content-Type': 'application/json'
        }
    
    def execute_query(self, table: str, method: str = 'GET', data: Optional[Dict] = None, params: Optional[Dict] = None):
        """Ejecuta consultas a Supabase"""
        try:
            url = f"{self.url}/rest/v1/{table}"
            
            if params:
                from urllib.parse import urlencode
                url += '?' + urlencode(params)
            
            response = requests.request(
                method=method,
                url=url,
                headers=self.headers,
                json=data
            )
            
            # ✅ Aceptar 200, 201 y 204 como respuestas exitosas
            if response.status_code in [200, 201, 204]:
                # 204 No Content: operación exitosa sin respuesta
                if response.status_code == 204:
                    logger.info(f"✅ Supabase {method} en {table}: Éxito (204 No Content)")
                    return True
                # 200 y 201: retornar JSON si hay contenido
                return response.json() if response.content else True
            else:
                logger.error(f"Error Supabase {table}: {response.status_code} - {response.text}")
                return None
                
        except Exception as e:
            logger.error(f"Error en Supabase query: {e}")
            return None

    
    def insert_route_request(self, origin_lat: float, origin_lng: float, destination_name: str):
        """Inserta una solicitud de ruta"""
        data = {
            'origin_lat': origin_lat,
            'origin_lng': origin_lng,
            'destination_name': destination_name,
            'user_ip': request.remote_addr,
            'user_agent': request.headers.get('User-Agent'),
            'session_id': str(uuid.uuid4())
        }
        return self.execute_query('route_requests', 'POST', data)
    
    def search_destinations(self, query: str) -> List[Dict]:
        """Busca destinos en la base de datos"""
        params = {
            'name': f'ilike.%{query}%',
            'select': 'id,name,latitude,longitude,address'
        }
        return self.execute_query('bus_stops', params=params) or []
    
    def get_transport_companies_by_route(self, route_id: str) -> List[Dict]:
        """Obtiene empresas de transporte por ruta"""
        params = {
            'route_id': f'eq.{route_id}',
            'active': 'eq.true',
            'select': '*'
        }
        return self.execute_query('transport_companies', params=params) or []
    
    def save_route_result(self, route_data: Dict) -> Optional[str]:
        """Guarda el resultado de una ruta calculada"""
        return self.execute_query('route_results', 'POST', route_data)
    
    def log_n8n_event(self, event_type: str, payload: Dict, status: str = 'success', error_message: str = None):
        """Registra eventos de n8n"""
        data = {
            'event_type': event_type,
            'payload': payload,
            'status': status,
            'error_message': error_message,
            'processing_time_ms': int(payload.get('processing_time_ms', 0))
        }
        return self.execute_query('n8n_events', 'POST', data)
    
    def get_all_bus_stops(self) -> List[Dict]:
        """Obtiene todas las paradas de bus"""
        params = {
            'select': 'id,name,latitude,longitude,route_id,address',
            'active': 'eq.true'
        }
        return self.execute_query('bus_stops', params=params) or []
    
    def get_transport_routes(self) -> List[Dict]:
        """Obtiene todas las rutas de transporte"""
        params = {
            'select': 'id,name,description,coordinates,distance_km,estimated_duration_min',
            'active': 'eq.true'
        }
        return self.execute_query('transport_routes', params=params) or []
    
    def get_route_analytics(self) -> Dict:
        """Obtiene estadísticas y calcula la precisión del sistema (average_confidence)."""
        
        # --- 1. Obtener Conteos Básicos (usando tu método actual) ---
        # Si la consulta devuelve [{'count': N}], el acceso es total_requests[0]['count']
        
        # Rutas Calculadas (total_requests)
        # Se asume que route_requests es la tabla que registra cada solicitud de ruteo
        total_requests_result = self.execute_query('route_requests', params={'select': 'count'})
        total_requests = total_requests_result[0]['count'] if total_requests_result and total_requests_result[0] and 'count' in total_requests_result[0] else 0

        # Rutas Exitosas (successful_routes)
        # Se asume que route_results es una tabla que guarda las rutas exitosas, o se podría filtrar route_requests.
        successful_routes_result = self.execute_query('route_results', params={'select': 'count'})
        successful_routes = successful_routes_result[0]['count'] if successful_routes_result and successful_routes_result[0] and 'count' in successful_routes_result[0] else 0

        # Empresas Activas (active_companies)
        active_companies_result = self.execute_query('transport_companies', params={'select': 'count', 'active': 'eq.true'})
        active_companies = active_companies_result[0]['count'] if active_companies_result and active_companies_result[0] and 'count' in active_companies_result[0] else 0
        
       # 3. Cálculo de Precisión (average_confidence)
        confidence_result = self.execute_query(
            table="route_results",
            method="GET",
            params={"select": "confidence_score"}  # ✅ Campo correcto según tu schema
        )
                
        average_confidence = 0.0
        if confidence_result:
            # Extraer valores de confianza correctamente
            confidences = [
                float(item['confidence_score'])  # ✅ Usar confidence_score, no confidence
                for item in confidence_result 
                if item.get('confidence_score') is not None
            ]
            
            # Calcular promedio
            if confidences:
                average_confidence = float(np.mean(confidences))
        
        return {
            'total_requests': total_requests,
            'successful_routes': successful_routes,
            'active_companies': active_companies,
            'average_confidence': average_confidence 
        }
        
    # DENTRO DE SupabaseClient (o una función auxiliar)
    def get_popular_destinations(self, limit: int = 5) -> List[Dict]:
        """Consulta la base de datos para obtener los destinos más solicitados."""
        
        try:
            # Usar la API REST de Supabase con agregación correcta
            url = f"{self.url}/rest/v1/rpc/get_popular_destinations"
            
            # Si no tienes una función RPC, usa esta consulta alternativa
            # que cuenta manualmente sin necesidad de GROUP BY
            params = {
                'select': 'destination_name',
                'destination_name': 'not.is.null',
                'order': 'created_at.desc',
                'limit': str(limit * 10)  # Obtener más registros para contar después
            }
            
            response = self.execute_query(
                table='route_requests',
                method='GET',
                params=params
            )
            
            if not response:
                return []
            
            # Contar manualmente los destinos en Python
            destination_counts = {}
            for item in response:
                dest = item.get('destination_name', 'Desconocido')
                destination_counts[dest] = destination_counts.get(dest, 0) + 1
            
            # Ordenar por conteo descendente y tomar los top N
            sorted_destinations = sorted(
                destination_counts.items(),
                key=lambda x: x[1],
                reverse=True
            )[:limit]
            
            # Formatear para el frontend
            popular_list = [
                {'name': name, 'count': count}
                for name, count in sorted_destinations
            ]
            
            return popular_list
            
        except Exception as e:
            logger.error(f"Error obteniendo destinos populares: {e}")
            return []

    
    def get_daily_analytics(self, days: int) -> List[Dict]:
        """
        Consulta la tabla 'route_analytics' para obtener estadísticas agregadas por día
        para el período especificado.
        """
        try:
            # 1. Calcular la fecha de inicio
            start_date = (datetime.now() - timedelta(days=days)).strftime('%Y-%m-%d')
            
            # 2. Parámetros de la consulta (filtrar y seleccionar las columnas necesarias)
            params = {
                # Filtrar por fecha de creación (gte = Greater Than or Equal)
                'date': f'gte.{start_date}', 
                # Seleccionar las columnas que necesita el frontend de Streamlit
                'select': 'date,total_requests,avg_estimated_time_min,avg_fare,most_popular_destination'
            }
            
            # 3. Ejecutar la consulta
            daily_data = self.execute_query(
                table='route_analytics', 
                method='GET', 
                params=params
            )
            
            # Asegurarse de devolver una lista (aunque esté vacía)
            return daily_data if daily_data is not None else []
            
        except Exception as e:
            logger.error(f"Error en get_daily_analytics: {e}")
            return []

# Cliente de Supabase
supabase = SupabaseClient(app.config['SUPABASE_URL'], app.config['SUPABASE_KEY'])

class RouteCalculator:
    def __init__(self):
        self.mapbox_token = app.config['MAPBOX_ACCESS_TOKEN']
        self.walking_route_cache = {}  # ✅ NUEVO: Cache para evitar llamadas repetidas a Mapbox
    
    def calculate_distance(self, lat1: float, lon1: float, lat2: float, lon2: float) -> float:
        """Calcula distancia en km entre dos puntos usando Haversine"""
        R = 6371  # Radio de la Tierra en km
        
        dlat = math.radians(lat2 - lat1)
        dlon = math.radians(lon2 - lon1)
        
        a = (math.sin(dlat/2) * math.sin(dlat/2) + 
             math.cos(math.radians(lat1)) * math.cos(math.radians(lat2)) * 
             math.sin(dlon/2) * math.sin(dlon/2))
        
        c = 2 * math.atan2(math.sqrt(a), math.sqrt(1-a))
        return R * c
    
    def find_nearest_bus_stops(self, lat: float, lng: float, max_distance_km: float = 2.0) -> List[Dict]:
        """Encuentra las paradas de bus más cercanas usando datos reales"""
        try:
            all_stops = supabase.get_all_bus_stops()
            stops_with_distance = []
            
            for stop in all_stops:
                distance = self.calculate_distance(lat, lng, stop['latitude'], stop['longitude'])
                if distance <= max_distance_km:
                    stop['distance_km'] = distance
                    stops_with_distance.append(stop)
            
            # ✅ OPTIMIZADO: Reducir de 5 a 2 paradas (60% menos procesamiento)
            stops_with_distance.sort(key=lambda x: x['distance_km'])
            return stops_with_distance[:2]  # Cambiado de [:5] a [:2]
            
        except Exception as e:
            logger.error(f"Error buscando paradas reales: {e}")
            return []
    
    def get_walking_route(self, origin_lat: float, origin_lng: float, dest_lat: float, dest_lng: float) -> Optional[Dict]:
        """Obtiene ruta a pie usando Mapbox Directions API con cache"""
        try:
            # ✅ NUEVO: Sistema de cache para evitar llamadas repetidas
            cache_key = f"{origin_lat:.4f},{origin_lng:.4f}-{dest_lat:.4f},{dest_lng:.4f}"
            
            # Si la ruta ya fue calculada, devolverla del cache
            if cache_key in self.walking_route_cache:
                logger.info(f"✅ Usando ruta en cache: {cache_key}")
                return self.walking_route_cache[cache_key]
            
            # Si no hay token, usar fallback con línea directa
            if not self.mapbox_token or self.mapbox_token == "tu_token_mapbox_aqui":
                distance = self.calculate_distance(origin_lat, origin_lng, dest_lat, dest_lng)
                result = {
                    'distance_km': distance,
                    'duration_min': int(distance * 15),
                    'geometry': None,
                    'steps': [f"Caminar {distance:.2f} km hacia la parada"],
                    'coordinates': [[origin_lng, origin_lat], [dest_lng, dest_lat]]
                }
                # ✅ Guardar en cache incluso el fallback
                self.walking_route_cache[cache_key] = result
                return result
            
            # Llamar a Mapbox API
            url = f"https://api.mapbox.com/directions/v5/mapbox/walking/{origin_lng},{origin_lat};{dest_lng},{dest_lat}"
            params = {
                'access_token': self.mapbox_token,
                'geometries': 'geojson',
                'steps': 'true',
                'overview': 'full'
            }
            
            # ✅ OPTIMIZADO: Reducir timeout de 10 a 5 segundos
            response = requests.get(url, params=params, timeout=5)  # Cambiado de timeout=10
            
            if response.status_code == 200:
                data = response.json()
                if data['routes']:
                    route = data['routes'][0]
                    
                    # Extraer coordenadas de la geometría
                    coordinates = route['geometry']['coordinates']
                    
                    result = {
                        'distance_km': route['distance'] / 1000,
                        'duration_min': round(route['duration'] / 60),
                        'geometry': route['geometry'],
                        'steps': [leg['maneuver']['instruction'] for leg in route['legs'][0]['steps']] if 'legs' in route else [],
                        'coordinates': coordinates
                    }
                    
                    # ✅ NUEVO: Guardar resultado en cache
                    self.walking_route_cache[cache_key] = result
                    logger.info(f"✅ Ruta guardada en cache: {cache_key}")
                    
                    return result
            
            # Si falla Mapbox, usar fallback
            logger.warning(f"Mapbox API falló (status {response.status_code}), usando fallback")
            distance = self.calculate_distance(origin_lat, origin_lng, dest_lat, dest_lng)
            fallback_result = {
                'distance_km': distance,
                'duration_min': int(distance * 15),
                'geometry': None,
                'steps': [f"Caminar {distance:.2f} km hacia la parada"],
                'coordinates': [[origin_lng, origin_lat], [dest_lng, dest_lat]]
            }
            self.walking_route_cache[cache_key] = fallback_result
            return fallback_result
            
        except requests.Timeout:
            # ✅ NUEVO: Manejo específico de timeout
            logger.error(f"⏱️ Timeout en Mapbox API después de 5 segundos")
            distance = self.calculate_distance(origin_lat, origin_lng, dest_lat, dest_lng)
            fallback_result = {
                'distance_km': distance,
                'duration_min': int(distance * 15),
                'geometry': None,
                'steps': [f"Caminar {distance:.2f} km hacia la parada"],
                'coordinates': [[origin_lng, origin_lat], [dest_lng, dest_lat]]
            }
            # Guardar fallback en cache para no intentar de nuevo
            cache_key = f"{origin_lat:.4f},{origin_lng:.4f}-{dest_lat:.4f},{dest_lng:.4f}"
            self.walking_route_cache[cache_key] = fallback_result
            return fallback_result
            
        except Exception as e:
            logger.error(f"Error en Mapbox API: {e}")
            # Usar fallback en caso de cualquier error
            distance = self.calculate_distance(origin_lat, origin_lng, dest_lat, dest_lng)
            return {
                'distance_km': distance,
                'duration_min': int(distance * 15),
                'geometry': None,
                'steps': [f"Caminar {distance:.2f} km hacia la parada"],
                'coordinates': [[origin_lng, origin_lat], [dest_lng, dest_lat]]
            }
    
    # ✅ NUEVO: Método para limpiar cache si crece mucho
    def clear_cache(self):
        """Limpia el cache de rutas a pie"""
        self.walking_route_cache = {}
        logger.info("Cache de rutas a pie limpiado")
    
    # ✅ NUEVO: Método para ver estadísticas del cache
    def get_cache_stats(self):
        """Obtiene estadísticas del cache"""
        return {
            'cache_size': len(self.walking_route_cache),
            'cached_routes': list(self.walking_route_cache.keys())
        }
    
# ============================================================
# ✅ FUNCIONES PARA BÚSQUEDA INTELIGENTE DE RUTAS
# ============================================================

def calculate_haversine_distance(lat1, lon1, lat2, lon2):
    """
    Calcula la distancia en kilómetros entre dos puntos usando la fórmula de Haversine
    """
    R = 6371  # Radio de la Tierra en km
    
    lat1_rad = math.radians(lat1)
    lat2_rad = math.radians(lat2)
    delta_lat = math.radians(lat2 - lat1)
    delta_lon = math.radians(lon2 - lon1)
    
    a = math.sin(delta_lat/2)**2 + math.cos(lat1_rad) * math.cos(lat2_rad) * math.sin(delta_lon/2)**2
    c = 2 * math.asin(math.sqrt(a))
    
    return R * c


def find_routes_near_destination(dest_lat, dest_lng, radius_km=0.5):
    """
    Encuentra rutas de transporte que pasen cerca del DESTINO
    Analiza el campo JSONB 'coordinates' de cada ruta
    
    Args:
        dest_lat: Latitud del destino
        dest_lng: Longitud del destino
        radius_km: Radio de búsqueda en kilómetros (default: 0.5km)
    
    Returns:
        Lista de rutas que pasan cerca del destino
    """
    try:
        logger.info(f"🔍 Buscando rutas que pasen cerca de ({dest_lat:.6f}, {dest_lng:.6f}) en radio de {radius_km}km")
        
        # Obtener todas las rutas activas
        all_routes = supabase.get_transport_routes()
        
        valid_routes = []
        
        for route in all_routes:
            if route.get('coordinates'):
                coordinates = route['coordinates']
                
                # Verificar si algún punto de la ruta está cerca del destino
                for coord in coordinates:
                    if isinstance(coord, dict) and 'lat' in coord and 'lng' in coord:
                        distance = calculate_haversine_distance(
                            dest_lat, dest_lng,
                            float(coord['lat']), float(coord['lng'])
                        )
                        
                        if distance <= radius_km:
                            valid_routes.append(route)
                            logger.info(f"   ✅ Ruta encontrada: {route['name']} (distancia: {distance:.2f}km)")
                            break  # Ya encontramos un punto cercano, no seguir buscando
        
        logger.info(f"✅ Total de rutas que pasan cerca del DESTINO: {len(valid_routes)}")
        return valid_routes
        
    except Exception as e:
        logger.error(f"❌ Error buscando rutas cerca del destino: {e}")
        import traceback
        logger.error(traceback.format_exc())
        return []


def find_stops_near_origin_for_routes(route_ids, origin_lat, origin_lng, radius_km=1.0):
    """
    Encuentra paradas CERCA DEL ORIGEN que pertenezcan a las rutas seleccionadas
    ✅ CRÍTICO: Esta es la clave del sistema
    
    Args:
        route_ids: Lista de IDs de rutas válidas
        origin_lat: Latitud del origen (ubicación del usuario)
        origin_lng: Longitud del origen
        radius_km: Radio de búsqueda en kilómetros (default: 1km)
    
    Returns:
        Lista de paradas cercanas al origen de las rutas válidas
    """
    try:
        if not route_ids:
            logger.warning("⚠️ No se proporcionaron IDs de rutas")
            return []
        
        logger.info(f"🔍 Buscando paradas cerca del ORIGEN ({origin_lat:.6f}, {origin_lng:.6f}) para {len(route_ids)} rutas")
        
        # ✅ CORRECCIÓN: Buscar paradas directamente con filtro de route_id
        stops_with_distance = []
        
        for route_id in route_ids:
            try:
                # Obtener paradas de esta ruta específica
                stops_response = supabase.execute_query(
                    'bus_stops',
                    method='GET',
                    params={
                        'route_id': f'eq.{route_id}',
                        'active': 'eq.true',
                        'select': 'id,name,latitude,longitude,route_id,address,has_shelter'
                    }
                )
                
                if not stops_response:
                    continue
                
                # Para cada parada, calcular distancia al origen
                for stop in stops_response:
                    try:
                        distance_to_origin = calculate_haversine_distance(
                            origin_lat, origin_lng,
                            float(stop['latitude']), float(stop['longitude'])
                        )
                        
                        # Solo incluir si está dentro del radio
                        if distance_to_origin <= radius_km:
                            # Obtener información de la ruta
                            route_info = supabase.execute_query(
                                'transport_routes',
                                method='GET',
                                params={
                                    'id': f'eq.{route_id}',
                                    'select': 'id,name,coordinates'
                                }
                            )
                            
                            # Obtener información de la empresa
                            company_info = supabase.execute_query(
                                'transport_companies',
                                method='GET',
                                params={
                                    'route_id': f'eq.{route_id}',
                                    'active': 'eq.true',
                                    'select': 'id,name,fare,frequency_min,reliability_score'
                                }
                            )
                            
                            if route_info and len(route_info) > 0:
                                route = route_info[0]
                                company = company_info[0] if company_info and len(company_info) > 0 else {}
                                
                                stop_data = {
                                    'id': stop['id'],
                                    'stop_name': stop['name'],
                                    'latitude': stop['latitude'],
                                    'longitude': stop['longitude'],
                                    'route_id': stop['route_id'],
                                    'route_name': route.get('name', 'Ruta desconocida'),
                                    'route_coordinates': route.get('coordinates', []),
                                    'company_id': company.get('id', ''),
                                    'company_name': company.get('name', 'Empresa desconocida'),
                                    'fare': company.get('fare', 1.5),
                                    'frequency_min': company.get('frequency_min', 15),
                                    'reliability_score': company.get('reliability_score', 0.75),
                                    'distance_to_origin_km': distance_to_origin
                                }
                                stops_with_distance.append(stop_data)
                                logger.info(f"   ✅ Parada: {stop['name']} - Distancia: {distance_to_origin:.2f}km")
                    except Exception as e:
                        logger.error(f"   ❌ Error procesando parada {stop.get('name', 'unknown')}: {e}")
                        continue
                        
            except Exception as e:
                logger.error(f"❌ Error obteniendo paradas para ruta {route_id}: {e}")
                continue
        
        # Ordenar por distancia al origen (más cercana primero)
        stops_with_distance.sort(key=lambda x: x['distance_to_origin_km'])
        
        logger.info(f"✅ Paradas cerca del ORIGEN (de rutas válidas): {len(stops_with_distance)}")
        
        return stops_with_distance[:10]  # Limitar a 10 paradas
        
    except Exception as e:
        logger.error(f"❌ Error buscando paradas cerca del origen: {e}")
        import traceback
        logger.error(traceback.format_exc())
        return []
def get_route_coordinates(route_id):
    transport_route = supabase.execute_query(
        'transport_routes',
        method='GET',
        params={
            'id': f'eq.{route_id}',
            'select': 'coordinates'
        }
    )
    if transport_route and isinstance(transport_route[0]['coordinates'], list):
        coords = transport_route[0]['coordinates']
        # Si el primer elemento es dict  {'lat': float, 'lng': float}
        if isinstance(coords[0], dict):
            converted = [ [float(p['lng']), float(p['lat'])] for p in coords if 'lat' in p and 'lng' in p ]
            if len(converted) >= 2:
                return converted
        # Si ya es lista de pares
        elif isinstance(coords[0], list) and len(coords[0]) == 2:
            if len(coords) >= 2:
                return coords
    return []  # Si no encuentra nada válido


class GeminiAIClient:
    def __init__(self, api_key: str):
        self.api_key = api_key
    
    def analyze_route_recommendation(self, origin: Dict, destination: Dict, available_routes: List[Dict]) -> Dict:
        """Usa Gemini AI para analizar y recomendar la mejor ruta"""
        try:
            if not self.api_key or self.api_key == "tu_gemini_api_key_aqui":
                return self._get_fallback_recommendation(available_routes)
            
            # Implementación real con Gemini API
            # (código similar al anterior pero funcionando)
            return self._get_fallback_recommendation(available_routes)
                
        except Exception as e:
            logger.error(f"Error en Gemini AI: {e}")
            return self._get_fallback_recommendation(available_routes)
    
    def _get_fallback_recommendation(self, routes: List[Dict]) -> Dict:
        """Recomendación basada en datos reales"""
        if not routes:
            return {
                'best_route_id': None,
                'confidence_score': 0.0,
                'reasoning': 'No hay rutas disponibles',
                'estimated_total_time': 0
            }
        
        # Lógica de recomendación basada en datos reales
        best_route = max(routes, key=lambda x: (
            x.get('reliability_score', 0) * 0.4 +
            (1 / x.get('walking_distance_km', 1)) * 0.3 +
            (1 / x.get('estimated_time_min', 30)) * 0.3
        ))
        
        return {
            'best_route_id': best_route.get('id'),
            'confidence_score': best_route.get('reliability_score', 0.7),
            'reasoning': 'Mejor ruta basada en confiabilidad, distancia y tiempo',
            'estimated_total_time': best_route.get('estimated_time_min', 30)
        }

# Instancias de servicios
route_calculator = RouteCalculator()
gemini_ai = GeminiAIClient(app.config['GEMINI_API_KEY'])

# Rutas de la API
@app.route('/api/health', methods=['GET'])
def health_check():
    """Endpoint de salud"""
    return jsonify({
        'status': 'healthy', 
        'timestamp': datetime.now().isoformat(),
        'database_connected': supabase.execute_query('route_requests') is not None
    })

@app.route('/api/search', methods=['GET'])
def search_destinations():
    """Busca destinos en la tabla 'destinations'"""
    query = request.args.get('q', '').strip()
    
    if len(query) < 3:
        return jsonify([])
    
    try:
        # ✅ Buscar en tabla 'destinations' con coordenadas correctas
        response = supabase.execute_query(
            'destinations',
            method='GET',
            params={
                'active': 'eq.true',
                'name': f'ilike.*{query}*',
                'select': 'id,name,latitude,longitude,address,category',
                'order': 'is_popular.desc,search_count.desc',
                'limit': '10'
            }
        )
        
        # ✅ LOGGING CRÍTICO
        logger.info(f"🔍 BÚSQUEDA: '{query}' - Resultados: {len(response)}")
        for dest in response:
            logger.info(f"   📍 {dest['name']}: {dest['latitude']}, {dest['longitude']}")
        
        # Incrementar contador de búsquedas
        if response and len(response) > 0:
            for dest in response:
                supabase.execute_query(
                    'destinations',
                    method='PATCH',
                    params={'id': f"eq.{dest['id']}"},
                    data={'search_count': dest.get('search_count', 0) + 1}
                )
        
        return jsonify(response)
    
    except Exception as e:
        logger.error(f"❌ Error en /api/search: {e}")
        import traceback
        logger.error(traceback.format_exc())
        return jsonify({'error': str(e)}), 500


@app.route('/api/calculate-route', methods=['POST'])
def calculate_route():
    """
    Calcular ruta óptima usando datos reales - CON N8N CORREGIDO
    FLUJO CORRECTO:
    1. Buscar rutas que pasen cerca del DESTINO
    2. De esas rutas, buscar paradas cerca del ORIGEN
    3. Calcular caminata ORIGEN → PARADA
    4. Recomendar mejor opción con N8N/Gemini
    """
    # Al inicio
    start_time = datetime.now()
    try:
        data = request.get_json()
        
        # Validar datos requeridos
        required_fields = ['origin_lat', 'origin_lng', 'destination_name']
        if not all(field in data for field in required_fields):
            return jsonify({'error': 'Datos incompletos'}), 400
        
        origin_lat = float(data['origin_lat'])
        origin_lng = float(data['origin_lng'])
        destination_name = data['destination_name']
        destination_lat = data.get('destination_lat')
        destination_lng = data.get('destination_lng')
        
        # ✅ GENERAR UUID ÚNICO
        request_id = str(uuid4())
        
        logger.info("=" * 70)
        logger.info(f"🆕 Iniciando cálculo de ruta - Request ID: {request_id}")
        logger.info(f"📍 ORIGEN: {origin_lat:.6f}, {origin_lng:.6f}")
        logger.info(f"🎯 DESTINO: {destination_name}")
        if destination_lat and destination_lng:
            logger.info(f"🎯 COORDS DESTINO: {destination_lat:.6f}, {destination_lng:.6f}")
        logger.info("=" * 70)
        
        # ✅ VALIDAR COORDENADAS DEL DESTINO
        if not destination_lat or not destination_lng:
            logger.error("❌ Coordenadas del destino no proporcionadas")
            return jsonify({
                'error': 'Se requieren coordenadas del destino',
                'success': False
            }), 400
        
        # Registrar solicitud en BD
        insert_data = {
            'id': request_id,
            'origin_lat': origin_lat,
            'origin_lng': origin_lng,
            'destination_name': destination_name,
            'destination_lat': destination_lat,
            'destination_lng': destination_lng,
            'user_ip': request.remote_addr,
            'user_agent': request.headers.get('User-Agent'),
            'session_id': str(uuid4())
        }
        
        supabase.execute_query('route_requests', 'POST', insert_data)
        logger.info(f"✅ Solicitud registrada en BD: {request_id}")
        
        # ========================================================================
        # ✅ PASO 1: BUSCAR RUTAS QUE PASEN CERCA DEL DESTINO
        # ========================================================================
        routes_near_destination = find_routes_near_destination(
            destination_lat,
            destination_lng,
            radius_km=0.5  # 500 metros del destino
        )
        
        if not routes_near_destination:
            logger.warning(f"⚠️ No se encontraron rutas cerca de {destination_name}")
            return jsonify({
                'error': f'No hay rutas de transporte que pasen cerca de {destination_name}',
                'success': False
            }), 404
        
        route_ids = [route['id'] for route in routes_near_destination]
        logger.info(f"🚌 Rutas que pasan cerca del DESTINO: {len(route_ids)}")
        for route in routes_near_destination:
            logger.info(f"   - {route['name']}")
        
        # ========================================================================
        # ✅ PASO 2: DE ESAS RUTAS, BUSCAR PARADAS CERCA DEL ORIGEN
        # ========================================================================
        stops_near_origin = find_stops_near_origin_for_routes(
            route_ids,
            origin_lat,
            origin_lng,
            radius_km=1.0  # 1km del origen
        )
        
        if not stops_near_origin:
            logger.warning(f"⚠️ No se encontraron paradas cerca del origen")
            return jsonify({
                'error': 'No hay paradas cercanas a tu ubicación para las rutas disponibles',
                'success': False
            }), 404
        
        logger.info(f"🚏 Paradas cerca del ORIGEN: {len(stops_near_origin)}")
        
        # ========================================================================
        # ✅ PASO 3: CALCULAR CAMINATA ORIGEN → PARADA PARA CADA OPCIÓN
        # ========================================================================
        all_routes = []
        
        for stop in stops_near_origin[:5]:  # Máximo 5 opciones
            # Calcular ruta a pie desde ORIGEN hasta PARADA
            walking_route = route_calculator.get_walking_route(
                origin_lat,      # ✅ Desde tu ubicación
                origin_lng,
                stop['latitude'], # ✅ Hasta la parada
                stop['longitude']
            )
            
            if walking_route:
                route_data = {
                    'id': f"{stop['company_id']}_{stop['id']}",
                    'company_id': stop['company_id'],
                    'stop_id': stop['id'],
                    'route_id': stop['route_id'],
                    'name': stop['company_name'],
                    'route_name': stop['route_name'],
                    'stop_name': stop['stop_name'],
                    'boarding_lat': stop['latitude'],
                    'boarding_lng': stop['longitude'],
                    'walking_distance_km': walking_route['distance_km'],
                    'walking_time_min': walking_route['duration_min'],
                    'estimated_time_min': 30,  # Tiempo estimado en bus
                    'fare': float(stop.get('fare', 1.5)),
                    'reliability_score': float(stop.get('reliability_score', 0.75)),
                    'frequency_min': stop.get('frequency_min', 15),
                    'walking_instructions': walking_route.get('steps', []),
                    'walking_route_coordinates': walking_route.get('coordinates', [])
                }
                all_routes.append(route_data)
                logger.info(f"   ✅ Opción: {stop['stop_name']} - Caminata: {walking_route['distance_km']:.2f}km")
        
        if not all_routes:
            return jsonify({
                'error': 'No se pudieron calcular rutas válidas',
                'success': False
            }), 500
        
        # ========================================================================
        # ✅ PASO 4: ENVIAR A N8N PARA RECOMENDACIÓN CON IA
        # ========================================================================
        ai_recommendation = None
        n8n_success = False
        n8n_error_details = None
        
        try:
            # ✅ PAYLOAD EXACTAMENTE COMO LO ESPERA n8n
            n8n_payload = {
                'request_id': request_id,
                'origin': {
                    'latitude': origin_lat,
                    'longitude': origin_lng
                },
                'destination': {
                    'name': destination_name,
                    'latitude': destination_lat,
                    'longitude': destination_lng
                },
                # ✅ CAMBIO CRÍTICO: "available_routes" en lugar de "routes"
                'available_routes': all_routes,
                'total_routes': len(all_routes),
                'timestamp': datetime.now().isoformat()
            }
            
            # ✅ LOGGING DETALLADO
            logger.info("=" * 60)
            logger.info(f"🔔 ENVIANDO A N8N - Request: {request_id}")
            logger.info(f"📍 URL: {app.config['N8N_WEBHOOK_URL']}")
            logger.info(f"📦 Total rutas: {len(all_routes)}")
            logger.info(f"📦 Campo rutas: 'available_routes' (no 'routes')")
            logger.info("=" * 60)
            
            # ✅ LLAMADA A n8n CON CONFIGURACIÓN OPTIMIZADA
            n8n_response = requests.post(
                app.config['N8N_WEBHOOK_URL'],
                json=n8n_payload,
                headers={
                    'Content-Type': 'application/json',
                    'User-Agent': 'TransportApp-API/1.0',
                    'Accept': 'application/json'
                },
                timeout=25
            )
            
            # ✅ ANÁLISIS COMPLETO DE LA RESPUESTA
            logger.info(f"📡 N8N RESPONSE - Status: {n8n_response.status_code}")
            
            if n8n_response.status_code == 200:
                try:
                    ai_recommendation = n8n_response.json()
                    logger.info(f"✅ N8N - Respuesta recibida: {json.dumps(ai_recommendation, indent=2)}")
                    
                    # ✅ VERIFICACIÓN FLEXIBLE DE LA ESTRUCTURA
                    if isinstance(ai_recommendation, dict):
                        # Buscar best_route_id en diferentes ubicaciones posibles
                        best_route_id = (
                            ai_recommendation.get('best_route_id') or
                            ai_recommendation.get('data', {}).get('best_route_id') or
                            ai_recommendation.get('recommendation', {}).get('best_route_id')
                        )
                        
                        if best_route_id:
                            n8n_success = True
                            # Asegurar que best_route_id esté en el nivel raíz
                            ai_recommendation['best_route_id'] = best_route_id
                            logger.info(f"✅ N8N - Ruta recomendada: {best_route_id}")
                        else:
                            n8n_error_details = "Estructura inválida: best_route_id no encontrado"
                            logger.warning(f"⚠️ N8N - {n8n_error_details}")
                    else:
                        n8n_error_details = f"Respuesta no es JSON válido: {type(ai_recommendation)}"
                        logger.error(f"❌ N8N - {n8n_error_details}")
                        
                except json.JSONDecodeError as e:
                    n8n_error_details = f"Error decodificando JSON: {e}"
                    logger.error(f"❌ N8N - {n8n_error_details}")
                    logger.error(f"📡 N8N - Response text: {n8n_response.text[:500]}")
            else:
                n8n_error_details = f"HTTP Error {n8n_response.status_code}: {n8n_response.text[:200]}"
                logger.error(f"❌ N8N - {n8n_error_details}")
                
        except requests.Timeout:
            n8n_error_details = "Timeout después de 25 segundos"
            logger.error(f"⏱️ N8N - {n8n_error_details}")
        except requests.ConnectionError as e:
            n8n_error_details = f"Error de conexión: {e}"
            logger.error(f"🔌 N8N - {n8n_error_details}")
        except Exception as e:
            n8n_error_details = f"Error inesperado: {e}"
            logger.error(f"❌ N8N - {n8n_error_details}")
            import traceback
            logger.error(traceback.format_exc())
        
        # ========================================================================
        # ✅ FALLBACK MEJORADO SI n8n FALLA
        # ========================================================================
        if not n8n_success:
            logger.warning(f"⚠️ Usando recomendación por defecto - Error N8N: {n8n_error_details}")
            
            if all_routes:
                # Selección automática basada en criterios múltiples
                best_route_candidate = min(
                    all_routes,
                    key=lambda r: (
                        r['walking_distance_km'] * 0.4 +
                        (r['estimated_time_min'] / 60) * 0.4 +
                        (1 - r['reliability_score']) * 0.2
                    )
                )
                
                ai_recommendation = {
                    'best_route_id': best_route_candidate['id'],
                    'confidence_score': 0.70,
                    'reasoning': f'Selección automática. N8N no disponible: {n8n_error_details}',
                    'fallback_used': True
                }
                logger.info(f"🔄 Usando fallback - Ruta: {best_route_candidate['id']}")
            else:
                return jsonify({'error': 'No hay rutas disponibles'}), 404
        
        # ========================================================================
        # ✅ BUSCAR LA RUTA SELECCIONADA (COMPATIBLE CON IDs COMPUESTOS)
        # ========================================================================
        best_route = None
        for route in all_routes:
            if route['id'] == ai_recommendation['best_route_id']:
                best_route = route
                break
        
        # ✅ FALLBACK SI NO ENCUENTRA LA RUTA RECOMENDADA
        if not best_route and all_routes:
            logger.warning(f"⚠️ Ruta recomendada no encontrada: {ai_recommendation['best_route_id']}")
            logger.warning(f"⚠️ Rutas disponibles: {[r['id'] for r in all_routes]}")
            
            # Usar la primera ruta como fallback
            best_route = all_routes[0]
            ai_recommendation['best_route_id'] = best_route['id']
            ai_recommendation['reasoning'] = f"Fallback: {ai_recommendation.get('reasoning', 'Ruta original no disponible')}"
            logger.info(f"🔄 Usando fallback de ruta: {best_route['id']}")
        
        # ========================================================================
        # ✅ OBTENER COORDENADAS DE LA RUTA DEL BUS
        # ========================================================================
        bus_route_coordinates = get_route_coordinates(best_route['route_id'])
        if best_route and best_route.get('route_id'):
            try:
                transport_route = supabase.execute_query(
                    'transport_routes',
                    method='GET',
                    params={
                        'id': f"eq.{best_route.get('route_id')}",
                        'select': 'coordinates'
                    }
                )
                
                if transport_route and len(transport_route) > 0:
                    coords = transport_route[0].get('coordinates')
                    
                    # ✅ VERIFICAR Y CONVERTIR SEGÚN EL FORMATO EN LA BD
                    if (coords and isinstance(coords, list) and 
                        len(coords) > 0 and 
                        isinstance(coords[0], list) and
                        len(coords[0]) == 2):
                        
                        first_coord = coords[0]
                        
                        # ✅ DETECTAR FORMATO BASADO EN RANGOS DE TRUJILLO
                        # Trujillo: Lat [-8.2, -7.9], Lng [-79.1, -78.9]
                        
                        # Si el primer valor está en rango de latitud → formato [lat, lng]
                        if -8.2 < first_coord[0] < -7.9:
                            # Convertir de [lat, lng] a [lng, lat]
                            bus_route_coordinates = [[point[1], point[0]] for point in coords]
                            logger.info(f"✅ Coords convertidas de [lat,lng] a [lng,lat]: {len(bus_route_coordinates)} puntos")
                            logger.info(f"📍 Primer punto corregido: {bus_route_coordinates[0]}")
                        
                        # Si el primer valor está en rango de longitud → formato [lng, lat]
                        elif -79.1 < first_coord[0] < -78.9:
                            # Ya está en formato correcto
                            bus_route_coordinates = coords
                            logger.info(f"✅ Coords ya en formato correcto [lng,lat]: {len(coords)} puntos")
                            logger.info(f"📍 Primer punto: {bus_route_coordinates[0]}")
                        
                        # Si no está en ningún rango, intentar detectar por magnitud
                        else:
                            if abs(first_coord[0]) < abs(first_coord[1]):
                                # El primer valor es menor → probablemente latitud
                                bus_route_coordinates = [[point[1], point[0]] for point in coords]
                                logger.warning(f"⚠️ Coords fuera de rango, detectadas como [lat,lng]. Convertidas.")
                            else:
                                bus_route_coordinates = coords
                                logger.warning(f"⚠️ Coords fuera de rango esperado, asumiendo [lng,lat]")
                            
                            logger.warning(f"⚠️ Coordenadas fuera del rango de Trujillo: {first_coord}")
                        
                        # ✅ VALIDACIÓN FINAL
                        if bus_route_coordinates:
                            sample_lng, sample_lat = bus_route_coordinates[0]
                            if -79.1 < sample_lng < -78.9 and -8.2 < sample_lat < -7.9:
                                logger.info(f"✅ Validación final OK: punto dentro de Trujillo")
                            else:
                                logger.error(f"❌ VALIDACIÓN FINAL FALLÓ: [{sample_lng}, {sample_lat}]")
                                
                    else:
                        logger.warning("⚠️ Formato de coordenadas inválido o vacío")
                
            except Exception as e:
                logger.error(f"❌ Error procesando coordenadas: {e}")
                
        # Obtener empresas de transporte para la ruta seleccionada
        selected_companies = []
        if best_route:
            companies = supabase.get_transport_companies_by_route(best_route.get('route_id'))
            selected_companies = companies or [{
                'id': best_route['company_id'],
                'name': best_route['name'],
                'route_name': best_route['route_name'],
                'fare': best_route['fare'],
                'frequency_min': best_route['frequency_min'],
                'reliability_score': best_route['reliability_score'],
                'estimated_duration_min': best_route['estimated_time_min']
            }]
        
        # ✅ ESTRUCTURA DE RESPUESTA COMPATIBLE CON STREAMLIT
        response_data = {
            'request_id': request_id,
            'route': {
                'origin_lat': origin_lat,
                'origin_lng': origin_lng,
                'destination_name': destination_name,
                'destination_lat': destination_lat,
                'destination_lng': destination_lng,
                'boarding_lat': best_route['boarding_lat'] if best_route else None,
                'boarding_lng': best_route['boarding_lng'] if best_route else None,
                'boarding_stop_name': best_route['stop_name'] if best_route else None,
                'walking_distance_km': best_route['walking_distance_km'] if best_route else 0,
                'walking_time_min': best_route['walking_time_min'] if best_route else 10,
                'estimated_time_min': best_route['estimated_time_min'] if best_route else 30,
                'estimated_fare': best_route['fare'] if best_route else 1.5,
                'confidence_score': ai_recommendation['confidence_score'],
                'walking_instructions': best_route['walking_instructions'] if best_route else [],
                'walking_route_coordinates': best_route['walking_route_coordinates'] if best_route else None,
                'bus_route_coordinates': bus_route_coordinates
            },
            'transport_companies': selected_companies,
            'ai_recommendation': {
                'reasoning': ai_recommendation['reasoning'],
                'confidence': ai_recommendation['confidence_score'],
                'source': 'n8n_gemini' if n8n_success else 'fallback',
                'n8n_success': n8n_success
            }
        }
        
        # Guardar resultado en BD
        if best_route:
            confidence_score = float(ai_recommendation.get('confidence_score', 0.7))
            route_result_data = {
                'request_id': request_id,
                'origin_lat': origin_lat,
                'origin_lng': origin_lng,
                'destination_lat': destination_lat or origin_lat,
                'destination_lng': destination_lng or origin_lng,
                'boarding_lat': best_route['boarding_lat'],
                'boarding_lng': best_route['boarding_lng'],
                'distance_km': best_route['walking_distance_km'],
                'estimated_time_min': best_route['estimated_time_min'],
                'estimated_fare': best_route['fare'],
                'confidence_score': confidence_score,
                'selected_route_id': best_route['route_id'],
                'n8n_used': n8n_success,
                'n8n_error_message': n8n_error_details if not n8n_success else None
            }
            supabase.save_route_result(route_result_data)
        
        # Log evento exitoso
        processing_time = (datetime.now() - start_time).total_seconds() * 1000
        supabase.log_n8n_event(
            'route_calculated',
            {
                'request_id': request_id,
                'processing_time_ms': int(processing_time),
                'routes_evaluated': len(all_routes),
                'n8n_used': n8n_success,
                'n8n_error': n8n_error_details
            },
            'success' if n8n_success else 'warning'
        )
        
        logger.info(f"✅ Ruta calculada en {processing_time:.0f}ms | N8N: {n8n_success}")
        # ⏱️ AGREGAR ESTA LÍNEA AQUÍ
        print(f"⏱️ {(datetime.now() - start_time).total_seconds():.2f} segundos")
        return jsonify(response_data)
        
    except Exception as e:
        logger.error(f"❌ Error en calculate_route: {e}")
        import traceback
        logger.error(traceback.format_exc())
        
        processing_time = (datetime.now() - start_time).total_seconds() * 1000
        supabase.log_n8n_event(
            'route_calculation_error',
            {'processing_time_ms': processing_time, 'error': str(e)},
            'error',
            str(e)
        )
        
        return jsonify({'error': 'Error interno del servidor'}), 500

    
@app.route('/api/analytics', methods=['GET'])
def get_analytics():
    """Obtiene estadísticas diarias para dashboard"""
    try:
        # Obtener parámetros
        # Se mantiene tu lógica para calcular start_date y end_date
        date = request.args.get('date')
        days = request.args.get('days', 7)
        
        # Consultar Supabase (usando la misma lógica)
        query = f"{Config.SUPABASE_URL}/rest/v1/route_analytics"
        
        if date:
            params = {"date": f"eq.{date}"}
        else:
            # Últimos N días
            end_date = datetime.now().date()
            start_date = end_date - timedelta(days=int(days))
            params = {
                "date": f"gte.{start_date}",
                "order": "date.desc"
            }
        
        response = requests.get(
            query,
            headers={
                'apikey': Config.SUPABASE_KEY,
                'Authorization': f'Bearer {Config.SUPABASE_KEY}'
            },
            params=params
        )
        
        if response.status_code == 200:
            # 🌟 CORRECCIÓN CLAVE: Devolver la lista pura de datos
            # Streamlit espera la lista de datos, no el envoltorio {'data': [...]}.
            return jsonify(response.json())
        
        # Si la respuesta de Supabase no es 200, devolver un error 500
        logger.error(f"Error Supabase en analytics: {response.text}")
        return jsonify({
            'success': False,
            'error': f'Error obteniendo analytics de Supabase. Código: {response.status_code}'
        }), 500
        
    except Exception as e:
        logger.error(f"Error en get_analytics: {str(e)}")
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/api/statistics', methods=['GET'])
def get_statistics():
    """Obtiene estadísticas generales del sistema"""
    try:
        # Usar el método existente get_route_analytics
        stats = supabase.get_route_analytics()
        
        # También obtener destinos populares
        popular_destinations = supabase.get_popular_destinations(limit=5)
        
        # Combinar datos
        response_data = {
            'total_requests': stats.get('total_requests', 0),
            'successful_routes': stats.get('successful_routes', 0),
            'active_companies': stats.get('active_companies', 0),
            'average_confidence': stats.get('average_confidence', 0.0),
            'popular_destinations': popular_destinations,
            'last_updated': datetime.now().isoformat()
        }
        
        return jsonify(response_data)
        
    except Exception as e:
        logger.error(f"Error en get_statistics: {e}")
        return jsonify({
            'total_requests': 0,
            'successful_routes': 0,
            'active_companies': 0,
            'average_confidence': 0.0,
            'popular_destinations': [],
            'error': str(e)
        }), 500


@app.route('/api/generate-report', methods=['POST'])
def generate_report():
    """Generar reporte PDF de la ruta con WeasyPrint"""
    start_time = datetime.now()
    
    try:
        data = request.get_json()
        route_result_id = data.get('route_result_id')
        
        # Validar route_result_id
        if not route_result_id:
            return jsonify({
                'success': False,
                'error': 'route_result_id es requerido'
            }), 400
        
        logger.info(f"Generando reporte para route_result_id: {route_result_id}")
        
        # 1. Obtener datos de la ruta desde Supabase
        route_data = supabase.execute_query(
            'route_results',
            method='GET',
            params={
                'id': f'eq.{route_result_id}',
                'select': '*'
            }
        )
        
        if not route_data or len(route_data) == 0:
            logger.warning(f"No se encontraron datos para route_result_id: {route_result_id}")
            return jsonify({
                'success': False,
                'error': 'No se encontraron datos para el ID proporcionado'
            }), 404
        
        route = route_data[0]
        
        # 2. Obtener información adicional (empresas, paradas)
        route_enriched = enrich_route_data(route)
        
        # 3. Preparar datos para el template
        report_data = prepare_report_data(route_enriched)
        
        # 4. Generar PDF con WeasyPrint
        pdf_buffer = generate_pdf_from_template(report_data)
        
        if not pdf_buffer:
            return jsonify({
                'success': False,
                'error': 'Error generando PDF'
            }), 500
        
        # 5. Convertir a base64 para respuesta
        pdf_buffer.seek(0)
        pdf_bytes = pdf_buffer.read()
        pdf_base64 = base64.b64encode(pdf_bytes).decode('utf-8')
        
        # 6. Generar metadata del reporte
        report_id = f"RPT-{int(datetime.now().timestamp())}"
        file_size = len(pdf_bytes)
        filename = f"reporte_ruta_{report_id}.pdf"
        
        # 7. Guardar registro en generated_reports
        try:
            supabase.execute_query(
                'generated_reports',
                method='POST',
                data={
                    'route_result_id': route_result_id,
                    'destination_name': report_data.get('destination_info', {}).get('name', 'Desconocido'),
                    'report_type': 'pdf',
                    'file_size_kb': math.ceil(file_size / 1024)
                }
            )
        except Exception as e:
            logger.warning(f"No se pudo guardar registro del reporte: {e}")
        
        # 8. Log evento exitoso
        processing_time = (datetime.now() - start_time).total_seconds() * 1000
        supabase.log_n8n_event(
            'report_generated',
            {
                'report_id': report_id,
                'route_result_id': route_result_id,
                'processing_time_ms': processing_time,
                'file_size_bytes': file_size
            },
            'success'
        )
        
        # 9. Respuesta exitosa
        return jsonify({
            'success': True,
            'report_id': report_id,
            'pdf_base64': pdf_base64,
            'file_size': file_size,
            'filename': filename,
            'generated_at': datetime.now().isoformat(),
            'message': 'Reporte PDF generado exitosamente'
        })
        
    except Exception as e:
        logger.error(f"Error generando reporte: {e}", exc_info=True)
        
        # Log error
        processing_time = (datetime.now() - start_time).total_seconds() * 1000
        supabase.log_n8n_event(
            'report_generation_error',
            {
                'processing_time_ms': processing_time,
                'error': str(e)
            },
            'error',
            str(e)
        )
        
        return jsonify({
            'success': False,
            'error': 'Error interno generando reporte',
            'details': str(e)
        }), 500


# ============================================
# FUNCIONES AUXILIARES PARA GENERACIÓN DE PDF
# ============================================

def enrich_route_data(route: Dict) -> Dict:
    """Enriquece los datos de la ruta con información adicional"""
    try:
        # Obtener empresas de transporte si hay route_id
        selected_route_id = route.get('selected_route_id')
        
        if selected_route_id:
            # Obtener información de la ruta
            transport_route = supabase.execute_query(
                'transport_routes',
                method='GET',
                params={
                    'id': f'eq.{selected_route_id}',
                    'select': '*'
                }
            )
            
            if transport_route and len(transport_route) > 0:
                route['transport_route'] = transport_route[0]
                
                # Obtener empresas de transporte
                companies = supabase.get_transport_companies_by_route(selected_route_id)
                route['transport_companies'] = companies
            else:
                route['transport_route'] = None
                route['transport_companies'] = []
        else:
            route['transport_route'] = None
            route['transport_companies'] = []
        
        return route
        
    except Exception as e:
        logger.error(f"Error enriqueciendo datos de ruta: {e}")
        route['transport_route'] = None
        route['transport_companies'] = []
        return route


def prepare_report_data(route: Dict) -> Dict:
    """Prepara y formatea los datos para el template PDF"""
    try:
        # Calcular tiempo de caminata
        walking_distance = route.get('distance_km', 0)
        walking_time = math.ceil(walking_distance * 15)  # ~15 min/km
        
        # Formatear empresas de transporte
        companies = []
        if route.get('transport_companies'):
            for idx, company in enumerate(route['transport_companies'], 1):
                companies.append({
                    'number': idx,
                    'name': company.get('name', 'Desconocido'),
                    'frequency': f"{company.get('frequency_min', 'N/A')} min",
                    'fare': f"S/ {float(company.get('fare', 0)):.2f}",
                    'reliability': f"{(float(company.get('reliability_score', 0)) * 100):.0f}%"
                })
        
        # Si no hay empresas, crear una por defecto
        if not companies:
            companies.append({
                'number': 1,
                'name': 'Información no disponible',
                'frequency': 'N/A',
                'fare': f"S/ {float(route.get('estimated_fare', 1.5)):.2f}",
                'reliability': 'N/A'
            })
        
        # Estructura de datos para el template
        report_data = {
            'title': "Reporte de Ruta - Geo-Guía Trujillo",
            'generated_date': datetime.now().strftime('%d de %B de %Y, %H:%M'),
            
            # Origen
            'origin': {
                'latitude': f"{float(route.get('origin_lat', 0)):.6f}",
                'longitude': f"{float(route.get('origin_lng', 0)):.6f}",
                'address': "Tu ubicación actual"
            },
            
            # Destino
            'destination_info': {
                'name': 'Destino solicitado',
                'latitude': f"{float(route.get('destination_lat', 0)):.6f}",
                'longitude': f"{float(route.get('destination_lng', 0)):.6f}"
            },
            
            # Punto de abordaje
            'boarding_point': {
                'latitude': f"{float(route.get('boarding_lat', 0)):.6f}",
                'longitude': f"{float(route.get('boarding_lng', 0)):.6f}",
                'distance_km': f"{walking_distance:.2f}",
                'walking_time_min': walking_time,
                'description': "Punto óptimo para abordar el transporte"
            },
            
            # Ruta seleccionada
            'selected_route': {
                'name': route.get('transport_route', {}).get('name', 'Ruta recomendada'),
                'description': route.get('transport_route', {}).get('description', 'Ruta óptima hacia tu destino'),
                'estimated_duration': int(route.get('estimated_time_min', 30)),
                'total_fare': f"S/ {float(route.get('estimated_fare', 1.5)):.2f}",
                'confidence': f"{(float(route.get('confidence_score', 0.85)) * 100):.0f}%"
            },
            
            # Empresas de transporte
            'transport_companies': companies,
            
            # Recomendaciones
            'recommendations': [
                f"Camina {walking_distance:.2f} km (aprox. {walking_time} min) hasta el punto de abordaje",
                "Busca los transportes listados en la tabla",
                f"El costo estimado total es de S/ {float(route.get('estimated_fare', 1.5)):.2f}",
                f"Tiempo total estimado: {int(route.get('estimated_time_min', 30))} minutos"
            ],
            
            # Mapa estático de Mapbox
            'map_image_url': generate_map_url(route)
        }
        
        return report_data
        
    except Exception as e:
        logger.error(f"Error preparando datos del reporte: {e}")
        raise


def generate_map_url(route: Dict) -> str:
    """Genera URL de mapa estático de Mapbox"""
    try:
        origin_lng = float(route.get('origin_lng', -79.038611))
        origin_lat = float(route.get('origin_lat', -8.114722))
        boarding_lng = float(route.get('boarding_lng', origin_lng))
        boarding_lat = float(route.get('boarding_lat', origin_lat))
        dest_lng = float(route.get('destination_lng', origin_lng))
        dest_lat = float(route.get('destination_lat', origin_lat))
        
        mapbox_token = app.config['MAPBOX_ACCESS_TOKEN']
        
        # Si no hay token configurado, retornar vacío
        if not mapbox_token or mapbox_token in [None, 'tu_token_mapbox_aqui', '']:
            return ""
        
        # Pins: A=Origen (azul), Bus=Abordaje (rojo), B=Destino (verde)
        url = (
            f"https://api.mapbox.com/styles/v1/mapbox/streets-v11/static/"
            f"pin-s-a+0000ff({origin_lng},{origin_lat}),"
            f"pin-s-bus+ff0000({boarding_lng},{boarding_lat}),"
            f"pin-s-b+00ff00({dest_lng},{dest_lat})/"
            f"auto/800x600@2x?access_token={mapbox_token}"
        )
        
        return url
        
    except Exception as e:
        logger.error(f"Error generando URL de mapa: {e}")
        return ""


def generate_pdf_from_template(report_data: Dict) -> Optional[BytesIO]:
    """Genera PDF usando WeasyPrint desde template HTML embebido"""
    try:
        # Usar template HTML embebido
        html_content = get_embedded_html_template(report_data)
        
        # Generar PDF
        pdf_buffer = BytesIO()
        HTML(string=html_content).write_pdf(
            pdf_buffer,
            stylesheets=[CSS(string=get_embedded_css())]
        )
        
        pdf_buffer.seek(0)
        return pdf_buffer
        
    except Exception as e:
        logger.error(f"Error generando PDF con WeasyPrint: {e}", exc_info=True)
        return None


def get_embedded_html_template(data: Dict) -> str:
    """Template HTML embebido para el PDF"""
    
    # Generar filas de la tabla de empresas
    company_rows = ''.join([
        f"<tr><td>{c['number']}</td><td>{c['name']}</td><td>{c['frequency']}</td><td>{c['fare']}</td><td>{c['reliability']}</td></tr>"
        for c in data.get('transport_companies', [])
    ])
    
    # Generar lista de recomendaciones
    recommendation_items = ''.join([
        f"<li>{rec}</li>"
        for rec in data.get('recommendations', [])
    ])
    
    # Sección de mapa (solo si hay URL)
    map_section = ''
    if data.get('map_image_url'):
        map_section = f"""
        <div class="section">
            <h2>🗺️ Mapa de Recorrido</h2>
            <div class="map-container">
                <img src="{data['map_image_url']}" alt="Mapa de ruta">
            </div>
        </div>
        """
    
    return f"""
    <!DOCTYPE html>
    <html lang="es">
    <head>
        <meta charset="UTF-8">
        <title>{data.get('title', 'Reporte de Ruta')}</title>
    </head>
    <body>
        <!-- Header -->
        <div class="header">
            <h1>🚍 {data.get('title', 'Reporte de Ruta')}</h1>
            <div class="subtitle">Generado el {data.get('generated_date', '')}</div>
        </div>

        <!-- Información del Viaje -->
        <div class="section">
            <h2>📍 Información del Viaje</h2>
            <div class="info-grid">
                <div class="info-box">
                    <label>Origen (Tu ubicación):</label>
                    {data['origin']['address']}<br>
                    <small>{data['origin']['latitude']}, {data['origin']['longitude']}</small>
                </div>
                <div class="info-box">
                    <label>Destino:</label>
                    {data['destination_info']['name']}<br>
                    <small>{data['destination_info']['latitude']}, {data['destination_info']['longitude']}</small>
                </div>
            </div>
        </div>

        <!-- Punto de Abordaje -->
        <div class="section">
            <h2>🚏 Punto de Abordaje Recomendado</h2>
            <div class="info-grid">
                <div class="info-box">
                    <label>Ubicación:</label>
                    {data['boarding_point']['latitude']}, {data['boarding_point']['longitude']}<br>
                    <small>{data['boarding_point']['description']}</small>
                </div>
                <div class="info-box">
                    <label>Distancia a caminar:</label>
                    <strong>{data['boarding_point']['distance_km']} km</strong><br>
                    <small>Tiempo estimado: {data['boarding_point']['walking_time_min']} minutos</small>
                </div>
            </div>
        </div>

        <!-- Ruta Seleccionada -->
        <div class="section">
            <h2>🛣️ Ruta Seleccionada</h2>
            <p><strong>{data['selected_route']['name']}</strong></p>
            <p>{data['selected_route']['description']}</p>
            <div class="info-grid">
                <div class="info-box">
                    <label>Duración Estimada:</label>
                    <strong>{data['selected_route']['estimated_duration']} minutos</strong>
                </div>
                <div class="info-box">
                    <label>Costo Total:</label>
                    <strong>{data['selected_route']['total_fare']}</strong>
                </div>
            </div>
            <p>Confianza de la recomendación: 
                <span class="badge badge-success">{data['selected_route']['confidence']}</span>
            </p>
        </div>

        <!-- Empresas de Transporte -->
        <div class="section">
            <h2>🚌 Empresas de Transporte Disponibles</h2>
            <table>
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Empresa</th>
                        <th>Frecuencia</th>
                        <th>Tarifa</th>
                        <th>Confiabilidad</th>
                    </tr>
                </thead>
                <tbody>
                    {company_rows}
                </tbody>
            </table>
        </div>

        {map_section}

        <!-- Recomendaciones -->
        <div class="section">
            <h2>💡 Recomendaciones</h2>
            <div class="recommendations">
                <ul>
                    {recommendation_items}
                </ul>
            </div>
        </div>

        <!-- Footer -->
        <div class="footer">
            <p><strong>Geo-Guía de Transporte Público - Trujillo</strong></p>
            <p>Sistema de recomendación inteligente de rutas</p>
        </div>
    </body>
    </html>
    """


def get_embedded_css() -> str:
    """CSS embebido para el PDF"""
    return """
        @page {
            size: A4;
            margin: 2cm;
        }
        
        body {
            font-family: 'Helvetica', Arial, sans-serif;
            line-height: 1.6;
            color: #333;
        }
        
        .header {
            text-align: center;
            border-bottom: 3px solid #2563eb;
            padding-bottom: 20px;
            margin-bottom: 30px;
        }
        
        .header h1 {
            color: #2563eb;
            margin: 0;
            font-size: 24pt;
        }
        
        .header .subtitle {
            color: #666;
            font-size: 11pt;
            margin-top: 10px;
        }
        
        .section {
            margin-bottom: 25px;
            page-break-inside: avoid;
        }
        
        .section h2 {
            background: #2563eb;
            color: white;
            padding: 10px;
            font-size: 14pt;
            margin-bottom: 15px;
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
            margin-bottom: 15px;
        }
        
        .info-box {
            border: 1px solid #e5e7eb;
            padding: 15px;
            border-radius: 5px;
            background: #f9fafb;
        }
        
        .info-box label {
            font-weight: bold;
            color: #2563eb;
            display: block;
            margin-bottom: 5px;
            font-size: 10pt;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }
        
        table thead {
            background: #2563eb;
            color: white;
        }
        
        table th, table td {
            padding: 10px;
            text-align: left;
            border: 1px solid #e5e7eb;
            font-size: 10pt;
        }
        
        table tbody tr:nth-child(even) {
            background: #f9fafb;
        }
        
        .recommendations {
            background: #fef3c7;
            border-left: 4px solid #f59e0b;
            padding: 15px;
        }
        
        .recommendations ul {
            margin: 5px 0;
            padding-left: 20px;
        }
        
        .recommendations li {
            margin-bottom: 8px;
        }
        
        .map-container {
            text-align: center;
            margin: 15px 0;
        }
        
        .map-container img {
            max-width: 100%;
            height: auto;
            border: 2px solid #e5e7eb;
            border-radius: 8px;
        }
        
        .badge {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 3px;
            font-weight: bold;
            font-size: 10pt;
        }
        
        .badge-success {
            background: #dcfce7;
            color: #166534;
        }
        
        .footer {
            margin-top: 40px;
            text-align: center;
            font-size: 9pt;
            color: #666;
            border-top: 1px solid #e5e7eb;
            padding-top: 20px;
        }
    """


@app.route('/api/system-status', methods=['GET'])
def system_status():
    """Estado del sistema y conexiones"""
    try:
        status = {
            'api': 'healthy',
            'database': 'connected' if supabase.execute_query('route_requests') is not None else 'disconnected',
            'gemini_ai': 'configured' if app.config['GEMINI_API_KEY'] not in [None, 'tu_gemini_api_key_aqui'] else 'not_configured',
            'mapbox': 'configured' if app.config['MAPBOX_ACCESS_TOKEN'] not in [None, 'tu_token_mapbox_aqui'] else 'not_configured',
            'n8n_webhook': 'configured' if app.config['N8N_WEBHOOK_URL'] not in [None, ''] else 'not_configured',
            'timestamp': datetime.now().isoformat()
        }
        return jsonify(status)
    except Exception as e:
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)