// Casos de prueba de la regla ruta-sin-protect (semgrep --test .semgrep/)
const authService = require("../services/AuthService");
const { protect } = require("../services/AuthService");
const router = require("express").Router();

// ruleid: ruta-sin-protect
router.get("/getAll/:userId", getActivitiesByUserId);

// ruleid: ruta-sin-protect
router.post("/addActivity/:userId", createActivityValidator, createActivity);

// ok: ruta-sin-protect
router.get("/:userId", authService.protect, authService.allowTo("admin"), getUser);

// ok: ruta-sin-protect
router.delete("/x/:id", protect, deleteThing);

// ok: ruta-sin-protect
router.post("/login", loginValidator, login); // nosemgrep: ruta-sin-protect -- ruta pública

const adminRouter = require("express").Router();
adminRouter.use(authService.protect);
// ok: ruta-sin-protect
adminRouter.get("/stats", getStats);
