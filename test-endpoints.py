import requests
import json

BASE_URL = "http://localhost:5000/api"
SESSION = requests.Session()

def test(name, method, endpoint, data=None, expected_status=200):
    """Prueba un endpoint y muestra resultado"""
    url = f"{BASE_URL}{endpoint}"

    try:
        if method == "GET":
            res = SESSION.get(url)
        elif method == "POST":
            res = SESSION.post(url, json=data)
        elif method == "PUT":
            res = SESSION.put(url, json=data)
        elif method == "DELETE":
            res = SESSION.delete(url)

        status = "✅" if res.status_code == expected_status else "❌"
        print(f"\n{status} {name}")
        print(f"   Status: {res.status_code} (esperado: {expected_status})")
        print(f"   Response: {json.dumps(res.json(), indent=2)[:200]}")
        return res.json()
    except Exception as e:
        print(f"\n❌ {name}")
        print(f"   Error: {str(e)}")
        return None


print("=" * 60)
print("PRUEBAS DE ENDPOINTS - RecipeShare")
print("=" * 60)

# 1. Ver recetas sin login
print("\n--- 1. RECETAS SIN LOGIN ---")
test("GET /recipes", "GET", "/recipes", expected_status=200)

# 2. Registrar usuario
print("\n--- 2. AUTENTICACIÓN ---")
reg_res = test("POST /register", "POST", "/register", {
    "name": "Test User",
    "email": "test@example.com",
    "password": "password123"
}, expected_status=201)

# 3. Login
login_res = test("POST /login", "POST", "/login", {
    "email": "test@example.com",
    "password": "password123"
}, expected_status=200)

# 4. Ver usuario actual
print("\n--- 3. USUARIO ACTUAL ---")
test("GET /me", "GET", "/me", expected_status=200)

# 5. Crear receta
print("\n--- 4. CREAR RECETA ---")
recipe_res = test("POST /recipes", "POST", "/recipes", {
    "title": "Mi Primera Receta",
    "description": "Una deliciosa receta de prueba",
    "ingredients": "Ingrediente 1\nIngrediente 2\nIngrediente 3",
    "steps": "Paso 1\nPaso 2\nPaso 3",
    "prep_minutes": 30
}, expected_status=201)

recipe_id = recipe_res["data"]["id"] if recipe_res else None

# 6. Ver receta específica
if recipe_id:
    print("\n--- 5. VER RECETA ESPECÍFICA ---")
    test(f"GET /recipes/{recipe_id}", "GET", f"/recipes/{recipe_id}", expected_status=200)

# 7. Like a receta
if recipe_id:
    print("\n--- 6. DAR LIKE ---")
    test(f"POST /recipes/{recipe_id}/like", "POST", f"/recipes/{recipe_id}/like", expected_status=201)

# 8. Favorita
if recipe_id:
    print("\n--- 7. MARCAR COMO FAVORITA ---")
    test(f"POST /recipes/{recipe_id}/favorite", "POST", f"/recipes/{recipe_id}/favorite", expected_status=201)

# 9. Ver favoritas
print("\n--- 8. VER FAVORITAS ---")
test("GET /favorites", "GET", "/favorites", expected_status=200)

# 10. Editar receta
if recipe_id:
    print("\n--- 9. EDITAR RECETA ---")
    test(f"PUT /recipes/{recipe_id}", "PUT", f"/recipes/{recipe_id}", {
        "title": "Mi Primera Receta (Editada)",
        "description": "Una deliciosa receta de prueba - MODIFICADA",
        "ingredients": "Ingrediente 1\nIngrediente 2\nIngrediente 3\nIngrediente 4",
        "steps": "Paso 1\nPaso 2\nPaso 3\nPaso 4",
        "prep_minutes": 45
    }, expected_status=200)

# 11. Logout
print("\n--- 10. LOGOUT ---")
test("POST /logout", "POST", "/logout", expected_status=200)

# 12. Intentar crear receta sin login (debe fallar)
print("\n--- 11. INTENTO SIN LOGIN (debe fallar) ---")
test("POST /recipes (sin login)", "POST", "/recipes", {
    "title": "No debería funcionar",
    "description": "Esto debería fallar",
    "ingredients": "Ingrediente",
    "steps": "Paso",
    "prep_minutes": 15
}, expected_status=401)

print("\n" + "=" * 60)
print("✅ PRUEBAS COMPLETADAS")
print("=" * 60)
