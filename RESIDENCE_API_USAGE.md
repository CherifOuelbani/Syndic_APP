# Residence API Usage Guide

## Overview
This guide explains how to use the residence validation and blocks API endpoints for the syndic project.

## API Endpoints

### 1. Validate Residence Code and Get Blocks
**Endpoint:** `/api/residence/validate-code`  
**Methods:** GET, POST  
**Purpose:** Validates a residence code and returns both residence info and blocks data in one call.

#### GET Request
```
GET /api/residence/validate-code?code=RES001
```

#### POST Request
```
POST /api/residence/validate-code
Content-Type: application/json

{
  "code": "RES001"
}
```

#### Success Response (200)
```json
{
  "success": true,
  "message": "Code de résidence valide",
  "data": {
    "residence": {
      "id": 1,
      "nom": "Test Residence",
      "code_residence": "RES001",
      "nombre_bloc": 3
    },
    "blocks": [
      {
        "id": 1,
        "name": "Bloc A",
        "etages": 5,
        "apartments_per_floor": 4,
        "total_apartments": 20
      },
      {
        "id": 2,
        "name": "Bloc B",
        "etages": 4,
        "apartments_per_floor": 3,
        "total_apartments": 12
      }
    ]
  }
}
```

#### Error Responses
- **404 Not Found:** `{"success": false, "message": "Résidence non trouvée"}`
- **400 Bad Request:** `{"success": false, "message": "Code de résidence requis"}`

---

### 2. Get Blocks by Residence Code
**Endpoint:** `/api/residences/{code}/blocks`  
**Method:** GET  
**Purpose:** Gets blocks for a specific residence by its code.

#### Request
```
GET /api/residences/RES001/blocks
```

#### Success Response (200)
```json
{
  "success": true,
  "data": {
    "residence": {
      "id": 1,
      "nom": "Test Residence",
      "code_residence": "RES001",
      "nombre_bloc": 3
    },
    "blocks": [
      {
        "id": 1,
        "name": "Bloc A",
        "etages": 5,
        "apartments_per_floor": 4,
        "total_apartments": 20
      }
    ]
  }
}
```

#### Error Response (404)
```json
{
  "success": false,
  "message": "Résidence non trouvée"
}
```

---

## Usage Examples

### cURL Examples

#### Validate Code (GET)
```bash
curl -X GET "http://localhost:8000/api/residence/validate-code?code=RES001" \
  -H "Accept: application/json"
```

#### Validate Code (POST)
```bash
curl -X POST "http://localhost:8000/api/residence/validate-code" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"code": "RES001"}'
```

#### Get Blocks
```bash
curl -X GET "http://localhost:8000/api/residences/RES001/blocks" \
  -H "Accept: application/json"
```

### JavaScript/Axios Examples

#### Validate Code
```javascript
// GET method
const validateCode = async (code) => {
  try {
    const response = await axios.get(`/api/residence/validate-code?code=${code}`);
    return response.data;
  } catch (error) {
    return error.response.data;
  }
};

// POST method
const validateCodePost = async (code) => {
  try {
    const response = await axios.post('/api/residence/validate-code', { code });
    return response.data;
  } catch (error) {
    return error.response.data;
  }
};
```

#### Get Blocks
```javascript
const getBlocks = async (code) => {
  try {
    const response = await axios.get(`/api/residences/${code}/blocks`);
    return response.data;
  } catch (error) {
    return error.response.data;
  }
};
```

### Flutter/Dart Examples

#### Validate Code
```dart
// GET method
Future<Map<String, dynamic>> validateCode(String code) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/api/residence/validate-code?code=$code'),
      headers: {'Accept': 'application/json'},
    );
    return json.decode(response.body);
  } catch (e) {
    return {'success': false, 'message': e.toString()};
  }
}

// POST method
Future<Map<String, dynamic>> validateCodePost(String code) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/api/residence/validate-code'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: json.encode({'code': code}),
    );
    return json.decode(response.body);
  } catch (e) {
    return {'success': false, 'message': e.toString()};
  }
}
```

#### Get Blocks
```dart
Future<Map<String, dynamic>> getBlocks(String code) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/api/residences/$code/blocks'),
      headers: {'Accept': 'application/json'},
    );
    return json.decode(response.body);
  } catch (e) {
    return {'success': false, 'message': e.toString()};
  }
}
```

---

## When to Use Which Endpoint

### Use `/api/residence/validate-code` when:
- You need to validate a residence code AND get blocks in one call
- You want to reduce the number of API calls
- You're implementing a registration flow that needs both validation and blocks

### Use `/api/residences/{code}/blocks` when:
- You already know the residence code is valid
- You only need blocks data
- You want a more RESTful approach

---

## Notes

- Both endpoints are **public** (no authentication required)
- All responses include proper HTTP status codes
- Error messages are in French as per project requirements
- The `total_apartments` field is calculated as `etages * apartments_per_floor`
- Base URL should be replaced with your actual server URL (e.g., `http://localhost:8000` or `https://yourdomain.com`)
