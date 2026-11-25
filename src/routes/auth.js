import { Router } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { pool } from '../db.js';
const router = Router();
const emailOK = s => typeof s === 'string' && /^\S+@\S+\.\S+$/.test(s) && s.length <= 255;
function tokenFor(user) { return jwt.sign({ sub: user.id, email: user.email, role: user.role }, process.env.JWT_SECRET, { expiresIn: '4h' }); }
router.post('/register', async (req,res) => {
  const { name, email, password } = req.body || {};
  if (typeof name !== 'string' || name.trim().length < 2 || name.trim().length > 120) return res.status(400).json({error:'Enter a name between 2 and 120 characters.'});
  if (!emailOK(email)) return res.status(400).json({error:'Enter a valid email address.'});
  if (typeof password !== 'string' || password.length < 8 || password.length > 72) return res.status(400).json({error:'Password must be between 8 and 72 characters.'});
  const hash = await bcrypt.hash(password, 12);
  try {
    const q = await pool.query('INSERT INTO users(full_name,email,password_hash) VALUES($1,$2,$3) RETURNING id,full_name,email,role', [name.trim(),email.trim().toLowerCase(),hash]);
    const user = q.rows[0]; res.status(201).json({ user, token: tokenFor(user) });
  } catch (e) { if (e.code === '23505') return res.status(409).json({error:'This email is already registered.'}); throw e; }
});
router.post('/login', async (req,res) => {
  const { email, password } = req.body || {};
  if (!emailOK(email) || typeof password !== 'string') return res.status(400).json({error:'Enter your email and password.'});
  const q = await pool.query('SELECT id,full_name,email,role,password_hash FROM users WHERE email=$1',[email.trim().toLowerCase()]);
  const user = q.rows[0];
  if (!user || !(await bcrypt.compare(password,user.password_hash))) return res.status(401).json({error:'Email or password is incorrect.'});
  delete user.password_hash; res.json({user,token:tokenFor(user)});
});
export default router;
