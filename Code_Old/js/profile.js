// Firebase config (nếu chưa có ở file HTML, thì thêm đoạn này vào)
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

// DOM elements
const elMail = document.getElementById("email");
const elName = document.getElementById("name");
const elPhone = document.getElementById("phone");
const elNameid = document.getElementById("nameid");
const elbtnlogout = document.getElementById("btnLog");
//const elMoney = document.getElementById("money");  // Cập nhật số dư vào đây
// Lấy thông tin người dùng từ Firebase Authentication + Realtime Database
firebase.auth().onAuthStateChanged(function(user) {
  if (user) {
    const uid = user.uid;

    if (!localStorage.getItem("userDataSynced")) {
    firebase.database().ref('users/' + uid).once('value')
      .then((snapshot) => {
        const userData = snapshot.val();

        if (userData) {
          elMail.value = userData.email || "";
          elName.value = userData.name || "";
          elPhone.value = userData.phone || "";
          elNameid.innerText = userData.name || "Người dùng";
        // Cập nhật số dư
        const balance = userData.balance || 0;
        elMoney && (elMoney.innerText = balance + "đ");

        localStorage.setItem("balance", balance);
        // Cập nhật localStorage
            //localStorage.setItem("balance", balance);
            localStorage.setItem("email", userData.email || "");
            localStorage.setItem("name", userData.name || "");
            localStorage.setItem("phone", userData.phone || "");

            // Đánh dấu đã sync
            localStorage.setItem("userDataSynced", "true");
      }
    })
      .catch((error) => {
        console.error("Lỗi khi lấy dữ liệu người dùng: ", error);
      });
    } else {
      // Đã sync lần trước -> load từ localStorage
      elMail.value = localStorage.getItem("email") || "";
      elName.value = localStorage.getItem("name") || "";
      elPhone.value = localStorage.getItem("phone") || "";
      elNameid.innerText = localStorage.getItem("name") || "Người dùng";

      //const balance = Number(localStorage.getItem("balance")) || 0;
      //elMoney && (elMoney.innerText = balance + "đ");
    }
  } else {
    // Chưa đăng nhập => quay về trang login
    window.location.href = "page-login.html";
  }
});

// Đăng xuất
elbtnlogout.addEventListener("click", function(e) {
  e.preventDefault();
  firebase.auth().signOut().then(() => {
    localStorage.clear();
    window.location.href = "page-login-register.html";
  }).catch((error) => {
    console.error("Lỗi khi đăng xuất: ", error);
  });
});
