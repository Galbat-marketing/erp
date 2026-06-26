// Import the functions you need from the SDKs you need
  import { initializeApp } from "https://www.gstatic.com/firebasejs/12.15.0/firebase-app.js";
  import { getAnalytics } from "https://www.gstatic.com/firebasejs/12.15.0/firebase-analytics.js";
  // TODO: Add SDKs for Firebase products that you want to use
  // https://firebase.google.com/docs/web/setup#available-libraries

  // Your web app's Firebase configuration
  // For Firebase JS SDK v7.20.0 and later, measurementId is optional
  const firebaseConfig = {
    apiKey: "AIzaSyBgfj--H3GjS6V1D3UVKzPp-0A0S71WGns",
    authDomain: "erpismel.firebaseapp.com",
    projectId: "erpismel",
    storageBucket: "erpismel.firebasestorage.app",
    messagingSenderId: "24189873810",
    appId: "1:24189873810:web:f7b5a071f389eade5d804b",
    measurementId: "G-HMV9602KM1"
  };

  // Initialize Firebase
  const app = initializeApp(firebaseConfig);
  const analytics = getAnalytics(app);