/**
 * Billet 22 - Configuration Firebase. Console Firebase > Parametres du projet >
 * Vos applications > Web (</>) : coller ici les valeurs affichees.
 */
export const firebaseConfig = {
  apiKey:            "AIzaSyA136FGtfssoZRrIndZIkzZV_uhHDfbYYg",
  authDomain:        "examen-pratique-cd5b0.firebaseapp.com",
  projectId:         "examen-pratique-cd5b0",
  storageBucket:     "examen-pratique-cd5b0.firebasestorage.app",
  messagingSenderId: "614161738636",
  appId:             "1:614161738636:web:faad70e55867b568b304a9"
};

/** Faux tant que la configuration est vide : l'application reste alors 100 % locale. */
export function isFirebaseConfigured(): boolean {
  return firebaseConfig.apiKey !== "";
}
