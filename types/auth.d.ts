export interface User {
  id: number;
  username: string;
  Em_Name: string;
  Em_imges: string;
  token: string;
  role: 'employee' | 'manager' | 'admin';
}