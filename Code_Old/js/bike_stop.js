// Initialize Firebase
const firebaseConfig = {
    apiKey: "AIzaSyCgIdFXjjgRoym-zGAH3STrGZws1MnVTD8",
    authDomain: "thuexedap-fb1fa.firebaseapp.com",
    databaseURL: "https://thuexedap-fb1fa-default-rtdb.asia-southeast1.firebasedatabase.app",
    projectId: "thuexedap-fb1fa",
    storageBucket: "thuexedap-fb1fa.firebasestorage.app", 
    messagingSenderId: "78988661823",
    appId: "1:78988661823:web:6a0527d2ea75a3f4b2548a"
  };
  
  firebase.initializeApp(firebaseConfig);
  const database = firebase.database();
  
  // Ghi dữ liệu lên Firebase
  function updateFirebaseBikeAndBlank(bike, blank) {
    database.ref('bike').set(bike);
    database.ref('blank').set(blank);
  }
  
  // Xử lý khi trạng thái khóa thay đổi
  function handleStatusKeyChange(statuskey) {
    let bike = parseInt(localStorage.getItem("bike")) || 10;
    let blank = parseInt(localStorage.getItem("blank")) || 0;
  
    if (statuskey === "đóng khóa") {
      bike = Math.min(10, bike + 1);
      blank = Math.max(0, blank - 1);
    } else if (statuskey === "mở khóa") {
      bike = Math.max(0, bike - 1);
      blank = Math.min(10, blank + 1);
    }
  
    localStorage.setItem("bike", bike);
    localStorage.setItem("blank", blank);
  
    updateFirebaseBikeAndBlank(bike, blank);
  }
  
  // Theo dõi thay đổi statuskey
  database.ref('statuskey').on('value', function(snapshot) {
    const statuskey = snapshot.val();
    console.log("Statuskey changed:", statuskey);
    handleStatusKeyChange(statuskey);
  });
  
  // Theo dõi dữ liệu bike và blank để cập nhật web
  database.ref().on('value', function(snapshot) {
    const data = snapshot.val();
    const bike = data?.bike ?? 0;
    const blank = data?.blank ?? 0;
  
    document.getElementById("so_xe_dap").textContent = bike;
    document.getElementById("cho_trong").textContent = blank;
  
    localStorage.setItem("bike", bike);
    localStorage.setItem("blank", blank);
  });
  