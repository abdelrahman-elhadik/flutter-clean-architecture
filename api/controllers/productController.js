import { getAllProducts, getProductById, toggleProductFavourite } from '../services/productService.js';

export async function listProducts(req, res) {
  const { popular, category, search, favourite } = req.query;
  console.log(`Fetching products: popular=${popular}, category=${category}, search=${search}, favourite=${favourite}`);
  const products = await getAllProducts({ popular, category, search, favourite });
  res.json(products);
}

export async function getProduct(req, res) {
  const product = await getProductById(req.params.id);
  if (!product) return res.status(404).json({ error: 'Not found' });
  res.json(product);
}

export async function toggleFavourite(req, res) {
  try {
    const product = await toggleProductFavourite(req.params.id);
    res.json(product);
  } catch (e) {
    res.status(404).json({ error: e.message });
  }
}
