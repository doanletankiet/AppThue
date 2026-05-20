const el20k = document.getElementById("20k");
const el50k = document.getElementById("50k");
const el100k = document.getElementById("100k");
const elMyMoney = document.getElementById("myMoney");
const elNaptien = document.getElementById("naptien");

let uid = null;

// Khởi tạo Firebase (nên copy phần config và init Firebase từ main.js để đảm bảo uid có giá trị)
const firebaseConfig = {
  apiKey: "AIzaSyCgIdFXjjgRoym-zGAH3STrGZws1MnVTD8",
  authDomain: "thuexedap-fb1fa.firebaseapp.com",
  databaseURL: "https://thuexedap-fb1fa-default-rtdb.asia-southeast1.firebasedatabase.app",
  projectId: "thuexedap-fb1fa",
  storageBucket: "thuexedap-fb1fa.firebasestorage.app",
  messagingSenderId: "78988661823",
  appId: "1:78988661823:web:6a0527d2ea75a3f4b2548a"
};

if (!firebase.apps.length) {
  firebase.initializeApp(firebaseConfig);
}

// Lấy uid khi user đã đăng nhập
firebase.auth().onAuthStateChanged((user) => {
  if (user) {
    uid = user.uid;
  } else {
    window.location.href = "page-login.html";
  }
});

// Xử lý chọn mệnh giá
el20k.addEventListener("click", function () {
  elMyMoney.innerText = '20000';
});

el50k.addEventListener("click", function () {
  elMyMoney.innerText = '50000';
});

el100k.addEventListener("click", function () {
  elMyMoney.innerText = '100000';
});

// Khi nhấn Nạp Tiền
elNaptien.addEventListener("click", function () {
  const napThem = parseInt(elMyMoney.innerText) || 0;

  if (napThem > 0 && uid) {
    let currentBalance = parseInt(localStorage.getItem("balance")) || 0;
    const newBalance = currentBalance + napThem;
    localStorage.setItem("balance", newBalance);

    // Cập nhật Firebase
    firebase.database().ref("users/" + uid + "/balance").set(newBalance)
      .then(() => {
        alert("Nạp tiền thành công!");
        // Reset lựa chọn và chuyển về main
        elMyMoney.innerText = '0';
        window.location.href = 'main.html';
      })
      .catch((error) => {
        alert("Lỗi khi cập nhật số dư: " + error.message);
      });
  } else {
    alert("Vui lòng chọn số tiền nạp hợp lệ hoặc đăng nhập.");
  }
});

// Cập nhật hiển thị nếu cần trên trang recharge
document.addEventListener("DOMContentLoaded", function () {
  const elmoney = document.getElementById("money");
  const balance = localStorage.getItem("balance") || "0";
  if (elmoney) {
    elmoney.innerText = `${balance}đ`;
  }
});

function logout() {
  localStorage.removeItem("balance");
  window.location.href = 'page-login.html';
}
