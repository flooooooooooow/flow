/* Auto-generated Python bindings for structs */
#define PY_SSIZE_T_CLEAN
#include <Python.h>
#include <stdint.h>

/* Forward declarations for Flow functions */


/* ===== Flow compiled code ===== */
@FLOWC_C@


/* ===== Python wrappers ===== */

static PyMethodDef structs_methods[] = {

    {NULL, NULL, 0, NULL}
};


static struct PyModuleDef structs_module = {
    PyModuleDef_HEAD_INIT,
    "structs",
    "Flow-generated module: structs",
    -1,
    structs_methods
};

PyMODINIT_FUNC PyInit_structs(void) {
    return PyModule_Create(&structs_module);
}
