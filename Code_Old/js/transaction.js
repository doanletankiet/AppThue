// transaction.js

document.addEventListener("DOMContentLoaded", () => {
    const elAmount = document.getElementById("amount");
    const elBalance = document.getElementById("balance");
  
    // Lấy số tiền đã bị trừ từ localStorage (do main.js lưu)
    let amount = localStorage.getItem("amount");
    if (!amount) amount = 0;
  
    // Lấy số dư mới từ localStorage
    let balance = localStorage.getItem("balance");
    if (!balance) balance = 0;
  
    // Hiển thị số tiền đã trừ
    if (elAmount) {
      elAmount.innerText = `${amount}đ`;
    }
  
    // Hiển thị số dư còn lại
    if (elBalance) {
      elBalance.innerText = `${balance}đ`;
    }
  });
  
  // Hàm nút quay về main.html (nếu có nút)
  function backToMain() {
    window.location.href = "main.html";
  }
  