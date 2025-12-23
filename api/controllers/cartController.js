import { getCartForUser, addCartItem, removeCartItem } from '../services/cartService.js';
import { createNotification } from '../services/notificationService.js';

export async function getCart(req, res) {
  const userId = req.user.id;
  const cart = await getCartForUser(userId);
  res.json(cart);
}

export async function addToCart(req, res) {
  try {
    const userId = req.user.id;
    const { productId, quantity } = req.body;

    if (!productId || !quantity) {
      return res.status(400).json({ error: "Missing productId or quantity" });
    }

    await addCartItem(userId, productId, quantity);

    await createNotification(
      userId,
      "Added to Cart 🛒",
      `You added an item (ID: ${productId}, Qty: ${quantity}) to your cart.`,
      "order"
    );

    res.json({ success: true });
  } catch (error) {
    console.error("Add to Cart Error:", error);
    res.status(500).json({ error: error.message });
  }
}

export async function removeFromCart(req, res) {
  try {
    const userId = req.user.id;
    const { productId } = req.params;

    if (!productId) {
      return res.status(400).json({ error: "Missing productId" });
    }

    await removeCartItem(userId, productId);

    await createNotification(
      userId,
      "Cart Updated ❌",
      "You removed an item from your cart.",
      "order"
    );

    res.json({ success: true });
  } catch (error) {
    console.error("Remove from Cart Error:", error);
    res.status(500).json({ error: error.message });
  }
}
