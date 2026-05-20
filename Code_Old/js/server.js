const express = require("express");
const cors = require("cors");
const bodyParser = require("body-parser");
const nodemailer = require("nodemailer");
const app = express();
const port = 4000;

app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// Tạo transporter dùng để gửi email
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "minhtu78952@gmail.com",          
    pass: "cune eeqd vpba rwri"              
  },
});

// Gửi OTP xác thực qua email
app.post("/send-otp", async (req, res) => {
  const { mail } = req.body;

  if (!mail) {
    return res.status(400).send("Thiếu email");
  }

  const mailOptions = {
    from: "your-email@gmail.com",
    to: mail,
    subject: "Xác thực tài khoản VBGO",
    html: `
      <p>Nhấn vào liên kết bên dưới để xác thực tài khoản VBGO:</p>
      <a href="http://localhost:5500/page-register.html?verified=true">Xác nhận tài khoản</a>
      <p>Nếu bạn không đăng ký VBGO, vui lòng bỏ qua email này.</p>
    `,
  };

  try {
    await transporter.sendMail(mailOptions);
    res.status(200).json({ message: "Đã gửi email xác thực." });
  } catch (error) {
    console.error("Lỗi gửi email:", error);
    res.status(500).json({ message: "Gửi email thất bại." });
  }
});

app.listen(port, () => {
  console.log(`✅ Server đang chạy tại http://localhost:${port}`);
});
