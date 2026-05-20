// Thêm hàm này để kiểm tra xem Firebase đã được khởi tạo hay chưa
function isFirebaseInitialized() {
    return firebase.apps.length > 0;
}

// Khởi tạo Firebase nếu chưa được khởi tạo
function initializeFirebase() {
    const firebaseConfig = {
        apiKey: "AIzaSyCgIdFXjjgRoym-zGAH3STrGZws1MnVTD8",
  authDomain: "thuexedap-fb1fa.firebaseapp.com",
  databaseURL: "https://thuexedap-fb1fa-default-rtdb.asia-southeast1.firebasedatabase.app",
  projectId: "thuexedap-fb1fa",
  storageBucket: "thuexedap-fb1fa.firebasestorage.app",
  messagingSenderId: "78988661823",
  appId: "1:78988661823:web:6a0527d2ea75a3f4b2548a"
    };

    if (!isFirebaseInitialized()) {
        firebase.initializeApp(firebaseConfig);
    }
}

function domReady(fn) {
    if (document.readyState === "complete" || document.readyState === "interactive") {
        setTimeout(fn, 1);
    } else {
        document.addEventListener("DOMContentLoaded", fn);
    }
}

domReady(function () {
    var myqr = document.getElementById('you-qr-result');
    var lastResult, countResult = 0;
    var statuskey, statuskey1;
    initializeFirebase(); // Khởi tạo Firebase

    function updateFirebaseStatus(status, location) {
        const firebaseConfig = {
            apiKey: "AIzaSyCgIdFXjjgRoym-zGAH3STrGZws1MnVTD8",
  authDomain: "thuexedap-fb1fa.firebaseapp.com",
  databaseURL: "https://thuexedap-fb1fa-default-rtdb.asia-southeast1.firebasedatabase.app",
  projectId: "thuexedap-fb1fa",
  storageBucket: "thuexedap-fb1fa.firebasestorage.app",
  messagingSenderId: "78988661823",
  appId: "1:78988661823:web:6a0527d2ea75a3f4b2548a"
        };

        if (!isFirebaseInitialized()) {
            firebase.initializeApp(firebaseConfig);
        }

        var database = firebase.database();

        // Update status at specified location on Firebase
        var statusRef = database.ref(location);
        statusRef.set(status, function (error) {
            if (error) {
                console.error("Failed to push data to Firebase:", error);
            } else {
                console.log("Data pushed to Firebase successfully!");
            }
        });
    }

    function onScanSuccess(decodeText) {
        if (decodeText !== lastResult) {
            ++countResult;
            lastResult = decodeText;
            myqr.innerHTML = 'You can ${countResult} : ${decodeText}';
            console.log(myqr.innerHTML);

            // Kiểm tra giá trị QR và đặt giá trị status
            // Kiểm tra giá trị QR và đặt giá trị status
const balance = parseInt(localStorage.getItem("balance")) || 0;

if (balance <= 0) {
    myqr.innerHTML = "Bạn phải nạp thêm tiền";
} else {
    if (decodeText === "https://zaloapp.com/qr/p/1dr91i7yf9t6q") {
        statuskey = "mở khóa";

        // Update Firebase with synchronized status
        updateFirebaseStatus(statuskey, 'statuskey');
        localStorage.setItem("statuskey", statuskey);

        redirectToMain();
    } else if (decodeText === "http://zaloapp.com/qr/p/12o5hvdntokny") {
        statuskey1 = "mở khóa";

        //updateFirebaseStatus(statuskey1, 'statuskey1');
        //localStorage.setItem("statuskey1", statuskey1);

        redirectToMain();
    } else {
        statuskey = "đóng khóa";
        statuskey1 = "đóng khóa";
        console.log("Setting status to đóng khóa");

        redirectToQRCode();

        updateFirebaseStatus(statuskey, 'statuskey');
        //updateFirebaseStatus(statuskey1, 'statuskey1');
    }
}

        }
    }

    var htmlscanner = new Html5QrcodeScanner(
        "my-qr-reader", { fps: 10, qrbox: 250 });
    htmlscanner.render(onScanSuccess);
});

function redirectToMain() {
    setTimeout(function () {
        window.location.href = "main.html";
    }, 1500); // Giả sử dừng sau 1 giây
}

function redirectToQRCode() {
    setTimeout(function () {
        window.location.href = "qr_code.html";
    }, 1500); // Giả sử dừng sau 1 giây
}


