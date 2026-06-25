# 健康管理系统 API 接口文档

## 概述

本文档定义了健康管理移动应用的后端接口规范。接口采用 RESTful 设计风格，使用 JSON 格式进行数据交换。

**基础 URL**: `http://<server>/api/v1`

**通用请求头**:
```
Content-Type: application/json
Accept: application/json
```

---

## 数据模型

### 枚举类型

#### 运动类型 (ExerciseType)
| 值 | 说明 |
|---|---|
| 0 | running - 跑步 |
| 1 | swimming - 游泳 |
| 2 | fitness - 健身 |
| 3 | cycling - 骑行 |
| 4 | yoga - 瑜伽 |
| 5 | other - 其他 |

#### 运动强度 (ExerciseIntensity)
| 值 | 说明 |
|---|---|
| 0 | low - 低 |
| 1 | medium - 中 |
| 2 | high - 高 |

#### 餐食类型 (MealType)
| 值 | 说明 |
|---|---|
| 0 | breakfast - 早餐 |
| 1 | lunch - 午餐 |
| 2 | dinner - 晚餐 |
| 3 | snack - 加餐 |

#### 性别 (Gender)
| 值 | 说明 |
|---|---|
| 0 | male - 男性 |
| 1 | female - 女性 |

### 营养成分 (Nutrients)
```json
{
  "calories": 250,       // 热量 (整数)
  "protein": 8.0,        // 蛋白质 (浮点数, 单位: 克)
  "carbs": 45.0,         // 碳水化合物 (浮点数, 单位: 克)
  "fat": 3.0             // 脂肪 (浮点数, 单位: 克)
}
```

### 用户资料 (UserProfile)
```json
{
  "name": "张三",
  "age": 30,
  "gender": 0,           // 性别枚举索引
  "height": 175.0,       // 身高 (厘米)
  "weight": 70.0,        // 体重 (公斤)
  "targetWeight": 65.0   // 目标体重 (公斤)
}
```

### 运动记录 (ExerciseRecord)
```json
{
  "id": "1",
  "type": 0,             // 运动类型枚举索引
  "duration": 30,         // 时长 (分钟)
  "intensity": 1,        // 运动强度枚举索引
  "calories": 300,       // 消耗卡路里
  "timestamp": "2024-01-15T10:30:00.000Z"  // ISO 8601 时间格式
}
```

### 饮食记录 (DietRecord)
```json
{
  "id": "1",
  "mealType": 0,         // 餐食类型枚举索引
  "foodName": "全麦面包",
  "portion": 100,        // 分量 (克)
  "nutrients": {
    "calories": 250,
    "protein": 8.0,
    "carbs": 45.0,
    "fat": 3.0
  },
  "timestamp": "2024-01-15T08:00:00.000Z"
}
```

### 每日统计 (DailyStats)
```json
{
  "date": "2024-01-15T00:00:00.000Z",
  "intakeCalories": 2000,   // 摄入卡路里
  "burnCalories": 500,      // 消耗卡路里
  "exerciseMinutes": 60     // 运动分钟数
}
```

---

## 接口列表

### 1. 用户认证接口

#### 1.1 用户注册
```
POST /auth/register
```

**请求体**:
```json
{
  "username": "zhangsan",
  "password": "123456",
  "email": "zhangsan@example.com",
  "phone": "13800138000"
}
```

**响应**: 201 Created
```json
{
  "id": "user-uuid-123",
  "username": "zhangsan",
  "email": "zhangsan@example.com"
}
```

#### 1.2 用户登录
```
POST /auth/login
```

**请求体**:
```json
{
  "username": "zhangsan",
  "password": "123456"
}
```

**响应**: 200 OK
```json
{
  "token": "jwt-token-string-here",
  "userId": "user-uuid-123",
  "username": "zhangsan",
  "expiresIn": 86400
}
```

#### 1.3 刷新 Token
```
POST /auth/refresh
```

**请求体**:
```json
{
  "refreshToken": "refresh-token-string"
}
```

**响应**: 200 OK
```json
{
  "token": "new-jwt-token",
  "expiresIn": 86400
}
```

#### 1.4 修改密码
```
POST /auth/password
```

**请求体**:
```json
{
  "oldPassword": "123456",
  "newPassword": "abcdef"
}
```

**响应**: 204 No Content

---

### 2. 用户资料接口

#### 2.1 获取用户资料
```
GET /user/profile
```

**响应示例**:
```json
{
  "name": "张三",
  "age": 30,
  "gender": 0,
  "height": 175.0,
  "weight": 70.0,
  "targetWeight": 65.0
}
```

#### 2.2 保存用户资料
```
POST /user/profile/save
```

**请求体**:
```json
{
  "name": "张三",
  "age": 30,
  "gender": 0,
  "height": 175.0,
  "weight": 70.0,
  "targetWeight": 65.0
}
```

**响应**: 204 No Content

---

### 3. 运动记录接口

#### 3.1 获取所有运动记录
```
GET /exercise/records
```

**响应示例**:
```json
[
  {
    "id": "1",
    "type": 0,
    "duration": 30,
    "intensity": 1,
    "calories": 300,
    "timestamp": "2024-01-15T10:30:00.000Z"
  },
  {
    "id": "2",
    "type": 1,
    "duration": 45,
    "intensity": 2,
    "calories": 450,
    "timestamp": "2024-01-14T15:00:00.000Z"
  }
]
```

#### 3.2 添加运动记录
```
POST /exercise/records/create
```

**请求体**:
```json
{
  "type": 0,
  "duration": 30,
  "intensity": 1,
  "calories": 300,
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

**响应**: 201 Created
```json
{
  "id": "3"
}
```

#### 3.3 更新运动记录
```
POST /exercise/records/{id}/update
```

**请求体**:
```json
{
  "type": 0,
  "duration": 45,
  "intensity": 1,
  "calories": 400,
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

**响应**: 204 No Content

#### 3.4 删除运动记录
```
POST /exercise/records/{id}/delete
```

**响应**: 204 No Content

---

### 4. 饮食记录接口

#### 4.1 获取所有饮食记录
```
GET /diet/records
```

**响应示例**:
```json
[
  {
    "id": "1",
    "mealType": 0,
    "foodName": "全麦面包",
    "portion": 100,
    "nutrients": {
      "calories": 250,
      "protein": 8.0,
      "carbs": 45.0,
      "fat": 3.0
    },
    "timestamp": "2024-01-15T08:00:00.000Z"
  }
]
```

#### 4.2 添加饮食记录
```
POST /diet/records/create
```

**请求体**:
```json
{
  "mealType": 0,
  "foodName": "全麦面包",
  "portion": 100,
  "nutrients": {
    "calories": 250,
    "protein": 8.0,
    "carbs": 45.0,
    "fat": 3.0
  },
  "timestamp": "2024-01-15T08:00:00.000Z"
}
```

**响应**: 201 Created
```json
{
  "id": "2"
}
```

#### 4.3 更新饮食记录
```
POST /diet/records/{id}/update
```

**请求体**:
```json
{
  "mealType": 0,
  "foodName": "全麦面包",
  "portion": 150,
  "nutrients": {
    "calories": 350,
    "protein": 12.0,
    "carbs": 60.0,
    "fat": 5.0
  },
  "timestamp": "2024-01-15T08:00:00.000Z"
}
```

**响应**: 204 No Content

#### 4.4 删除饮食记录
```
POST /diet/records/{id}/delete
```

**响应**: 204 No Content

---

### 5. 统计接口

#### 5.1 获取每日统计
```
GET /stats/daily?date=2024-01-15T00:00:00.000Z
```

**Query Parameters**:
| 参数 | 类型 | 必填 | 说明 |
|---|---|---|---|
| date | string | 是 | ISO 8601 格式日期 |

**响应示例**:
```json
{
  "date": "2024-01-15T00:00:00.000Z",
  "intakeCalories": 2000,
  "burnCalories": 500,
  "exerciseMinutes": 60
}
```

#### 5.2 获取周统计 (最近7天)
```
GET /stats/weekly
```

**响应示例**:
```json
[
  {
    "date": "2024-01-15T00:00:00.000Z",
    "intakeCalories": 2000,
    "burnCalories": 500,
    "exerciseMinutes": 60
  },
  {
    "date": "2024-01-14T00:00:00.000Z",
    "intakeCalories": 1800,
    "burnCalories": 400,
    "exerciseMinutes": 45
  }
  // ... 共7天数据
]
```

#### 5.3 获取月统计 (最近30天)
```
GET /stats/monthly
```

**响应示例**:
```json
[
  {
    "date": "2024-01-15T00:00:00.000Z",
    "intakeCalories": 2000,
    "burnCalories": 500,
    "exerciseMinutes": 60
  }
  // ... 共30天数据
]
```

#### 5.4 获取运动类型分布
```
GET /stats/exercise/distribution
```

**响应示例**:
```json
{
  "0": 120,    // 跑步: 120分钟
  "1": 90,     // 游泳: 90分钟
  "2": 180,    // 健身: 180分钟
  "3": 60,     // 骑行: 60分钟
  "4": 45      // 瑜伽: 45分钟
}
```

#### 5.5 获取营养摄入汇总
```
GET /stats/nutrient/summary
```

**响应示例**:
```json
{
  "calories": 15000,
  "protein": 500.0,
  "carbs": 2000.0,
  "fat": 450.0
}
```

---

## 错误响应

所有接口在发生错误时返回统一的错误响应格式：

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "错误描述信息"
  }
}
```

### 常见 HTTP 状态码

| 状态码 | 说明 |
|---|---|
| 200 | 成功 |
| 201 | 创建成功 |
| 204 | 操作成功，无返回内容 |
| 400 | 请求参数错误 |
| 401 | 未授权 |
| 404 | 资源不存在 |
| 500 | 服务器内部错误 |

---

## 部署配置

### 修改 API 地址

在 Flutter 项目中修改 `lib/data/api/api_constants.dart` 文件：

```dart
class ApiConstants {
  // 修改为实际的后端服务器地址
  static const String baseUrl = 'http://your-server-ip:8080/api/v1';
}
```

### 启用/禁用远程 API

在 `lib/data/mock/health_data_repository.dart` 中控制：

```dart
// 设置为 true 使用后端 API，false 使用本地存储
HealthDataRepository.useRemoteApi = true;
```

---

## 数据库设计建议 (MySQL)

### 用户认证表 (users)
```sql
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

### 用户资料表 (user_profiles)
```sql
CREATE TABLE user_profiles (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL UNIQUE,
    name VARCHAR(100),
    age INT,
    gender TINYINT,
    height DECIMAL(5,1),
    weight DECIMAL(5,1),
    target_weight DECIMAL(5,1),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

### 运动记录表 (exercise_records)
```sql
CREATE TABLE exercise_records (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    type TINYINT NOT NULL,
    duration INT NOT NULL,
    intensity TINYINT NOT NULL,
    calories INT NOT NULL,
    timestamp DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

### 饮食记录表 (diet_records)
```sql
CREATE TABLE diet_records (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    meal_type TINYINT NOT NULL,
    food_name VARCHAR(200) NOT NULL,
    portion INT NOT NULL,
    calories INT NOT NULL,
    protein DECIMAL(6,1),
    carbs DECIMAL(6,1),
    fat DECIMAL(6,1),
    timestamp DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

### 每日统计表 (daily_stats) - 预计算
```sql
CREATE TABLE daily_stats (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    stat_date DATE NOT NULL,
    intake_calories INT DEFAULT 0,
    burn_calories INT DEFAULT 0,
    exercise_minutes INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_user_date (user_id, stat_date),
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

### 每周统计表 (weekly_stats) - 预计算
```sql
CREATE TABLE weekly_stats (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    week_start DATE NOT NULL,
    total_intake_calories INT DEFAULT 0,
    total_burn_calories INT DEFAULT 0,
    total_exercise_minutes INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_user_week (user_id, week_start),
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

### 索引建议
```sql
-- 用户认证
CREATE INDEX idx_users_username ON users(username);

-- 运动记录按用户和时间查询
CREATE INDEX idx_exercise_user_time ON exercise_records(user_id, timestamp);

-- 饮食记录按用户和时间查询
CREATE INDEX idx_diet_user_time ON diet_records(user_id, timestamp);

-- 每日统计按用户和日期查询
CREATE INDEX idx_daily_stats_user_date ON daily_stats(user_id, stat_date);

-- 每周统计按用户和周查询
CREATE INDEX idx_weekly_stats_user_week ON weekly_stats(user_id, week_start);
```

### 统计数据同步建议

当运动记录或饮食记录新增/修改/删除时，需要同步更新统计表：

```sql
-- 示例：新增运动记录后更新每日统计
INSERT INTO daily_stats (id, user_id, stat_date, burn_calories, exercise_minutes)
VALUES (UUID(), 'user_id', CURDATE(), 'calories', 'duration')
ON DUPLICATE KEY UPDATE 
    burn_calories = burn_calories + VALUES(burn_calories),
    exercise_minutes = exercise_minutes + VALUES(exercise_minutes);
```

也可以在应用层通过定时任务（如每天凌晨）或消息队列异步处理。
```
