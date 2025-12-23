import { createOrder, getOrdersForUser } from '../services/orderService.js';
import { createNotification } from '../services/notificationService.js';
import { clearCartForUser } from '../services/cartService.js';

export async function checkout(req, res) {
  try {
    const userId = req.user.id;
    const { cartItems, totalAmount } = req.body;

    // Clear cart from database
    await clearCartForUser(userId);

    // In a real app we'd save to orders table
    // For now we simulate success and notify
    await createNotification(
      userId,
      "Order Placed Successfully! 🎉",
      `Your order for $${totalAmount} has been received.`,
      "order"
    );

    res.json({ success: true, message: "Order placed successfully" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
}

export async function listOrders(req, res) {
  try {
    const userId = req.user.id;
    const orders = await getOrdersForUser(userId);
    res.json(orders);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
}
