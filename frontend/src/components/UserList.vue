<template>
  <div class="user-list-container">
    <!-- 添加用户表单 -->
    <div class="add-user-section">
      <h2>{{ isEditing ? '✏️ 编辑用户' : '➕ 添加用户' }}</h2>
      <form @submit.prevent="isEditing ? updateUser() : createUser()" class="user-form">
        <div class="form-group">
          <label>姓名:</label>
          <input v-model="form.name" type="text" placeholder="请输入姓名" required />
        </div>
        <div class="form-group">
          <label>邮箱:</label>
          <input v-model="form.email" type="email" placeholder="请输入邮箱" required />
        </div>
        <div class="form-group">
          <label>年龄:</label>
          <input v-model.number="form.age" type="number" placeholder="请输入年龄" min="1" max="150" required />
        </div>
        <div class="form-actions">
          <button type="submit" class="btn btn-primary">
            {{ isEditing ? '更新' : '添加' }}
          </button>
          <button v-if="isEditing" @click="cancelEdit" type="button" class="btn btn-secondary">
            取消
          </button>
        </div>
      </form>
    </div>

    <!-- 用户列表 -->
    <div class="users-section">
      <h2>📋 用户列表</h2>
      
      <div v-if="loading" class="loading">加载中...</div>
      
      <div v-else-if="error" class="error">{{ error }}</div>
      
      <div v-else-if="users.length === 0" class="empty">
        暂无用户数据
      </div>
      
      <table v-else class="users-table">
        <thead>
          <tr>
            <th>ID</th>
            <th>姓名</th>
            <th>邮箱</th>
            <th>年龄</th>
            <th>创建时间</th>
            <th>操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="user in users" :key="user.id">
            <td>{{ user.id }}</td>
            <td>{{ user.name }}</td>
            <td>{{ user.email }}</td>
            <td>{{ user.age }}</td>
            <td>{{ formatDate(user.created_at) }}</td>
            <td class="actions">
              <button @click="editUser(user)" class="btn btn-edit">编辑</button>
              <button @click="deleteUserConfirm(user.id)" class="btn btn-delete">删除</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script>
import axios from 'axios'

// API 基础 URL 配置
// 开发模式（npm run dev）：使用环境变量或默认 http://localhost:8080/api
// 生产模式（Docker）：使用相对路径 /api，通过 Nginx 代理
const API_BASE_URL = import.meta.env.VITE_API_URL || (import.meta.env.DEV ? 'http://localhost:8080/api' : '/api')

export default {
  name: 'UserList',
  data() {
    return {
      users: [],
      form: {
        name: '',
        email: '',
        age: null
      },
      isEditing: false,
      editingId: null,
      loading: false,
      error: null
    }
  },
  mounted() {
    this.fetchUsers()
  },
  methods: {
    async fetchUsers() {
      this.loading = true
      this.error = null
      try {
        const response = await axios.get(`${API_BASE_URL}/users`)
        this.users = response.data.data || []
      } catch (err) {
        this.error = '获取用户列表失败: ' + (err.response?.data?.error || err.message)
      } finally {
        this.loading = false
      }
    },
    
    async createUser() {
      try {
        await axios.post(`${API_BASE_URL}/users`, this.form)
        this.resetForm()
        this.fetchUsers()
        alert('用户添加成功！')
      } catch (err) {
        alert('添加用户失败: ' + (err.response?.data?.error || err.message))
      }
    },
    
    editUser(user) {
      this.isEditing = true
      this.editingId = user.id
      this.form = {
        name: user.name,
        email: user.email,
        age: user.age
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    },
    
    async updateUser() {
      try {
        await axios.put(`${API_BASE_URL}/users/${this.editingId}`, this.form)
        this.resetForm()
        this.fetchUsers()
        alert('用户更新成功！')
      } catch (err) {
        alert('更新用户失败: ' + (err.response?.data?.error || err.message))
      }
    },
    
    cancelEdit() {
      this.resetForm()
    },
    
    async deleteUserConfirm(id) {
      if (confirm('确定要删除这个用户吗？')) {
        try {
          await axios.delete(`${API_BASE_URL}/users/${id}`)
          this.fetchUsers()
          alert('用户删除成功！')
        } catch (err) {
          alert('删除用户失败: ' + (err.response?.data?.error || err.message))
        }
      }
    },
    
    resetForm() {
      this.form = {
        name: '',
        email: '',
        age: null
      }
      this.isEditing = false
      this.editingId = null
    },
    
    formatDate(dateString) {
      if (!dateString) return '-'
      const date = new Date(dateString)
      return date.toLocaleString('zh-CN')
    }
  }
}
</script>

<style scoped>
.user-list-container {
  display: grid;
  gap: 30px;
}

.add-user-section,
.users-section {
  background: white;
  border-radius: 12px;
  padding: 30px;
  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
}

h2 {
  color: #333;
  margin-bottom: 20px;
  font-size: 1.5rem;
}

.user-form {
  display: grid;
  gap: 20px;
}

.form-group {
  display: grid;
  gap: 8px;
}

.form-group label {
  font-weight: 600;
  color: #555;
}

.form-group input {
  padding: 12px;
  border: 2px solid #e0e0e0;
  border-radius: 8px;
  font-size: 1rem;
  transition: border-color 0.3s;
}

.form-group input:focus {
  outline: none;
  border-color: #667eea;
}

.form-actions {
  display: flex;
  gap: 10px;
  margin-top: 10px;
}

.btn {
  padding: 12px 24px;
  border: none;
  border-radius: 8px;
  font-size: 1rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s;
}

.btn-primary {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
}

.btn-primary:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
}

.btn-secondary {
  background: #6c757d;
  color: white;
}

.btn-secondary:hover {
  background: #5a6268;
}

.btn-edit {
  background: #ffc107;
  color: #333;
  padding: 8px 16px;
  font-size: 0.9rem;
}

.btn-edit:hover {
  background: #ffb300;
}

.btn-delete {
  background: #dc3545;
  color: white;
  padding: 8px 16px;
  font-size: 0.9rem;
}

.btn-delete:hover {
  background: #c82333;
}

.users-table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 20px;
}

.users-table thead {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
}

.users-table th,
.users-table td {
  padding: 15px;
  text-align: left;
  border-bottom: 1px solid #e0e0e0;
}

.users-table tbody tr:hover {
  background: #f8f9fa;
}

.actions {
  display: flex;
  gap: 10px;
}

.loading,
.error,
.empty {
  text-align: center;
  padding: 40px;
  color: #666;
  font-size: 1.1rem;
}

.error {
  color: #dc3545;
}

@media (max-width: 768px) {
  .users-table {
    font-size: 0.9rem;
  }
  
  .users-table th,
  .users-table td {
    padding: 10px;
  }
  
  .actions {
    flex-direction: column;
  }
}
</style>

