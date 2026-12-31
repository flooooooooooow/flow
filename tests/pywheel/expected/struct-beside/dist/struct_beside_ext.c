/* Auto-generated Python bindings for struct_beside */
#define PY_SSIZE_T_CLEAN
#include <Python.h>
#include <stdint.h>

/* Forward declarations for Flow functions */


/* ===== Flow compiled code ===== */
@FLOWC_C@


/* ===== Python wrappers ===== */

static PyObject* py_hypotenuse(PyObject* self, PyObject* args) {
    double x;
    double y;
    
    if (!PyArg_ParseTuple(args, "dd", &x, &y)) {
        return NULL;
    }
    
    double result = hypotenuse(x, y);
    return PyFloat_FromDouble(result);
}


static PyObject* py_answer(PyObject* self, PyObject* args) {

    
    if (!PyArg_ParseTuple(args, "")) {
        return NULL;
    }
    
    int32_t result = answer();
    return PyLong_FromLong(result);
}


static PyMethodDef struct_beside_methods[] = {
    {"hypotenuse", py_hypotenuse, METH_VARARGS, "hypotenuse function"},
    {"answer", py_answer, METH_VARARGS, "answer function"},
    {NULL, NULL, 0, NULL}
};


static struct PyModuleDef struct_beside_module = {
    PyModuleDef_HEAD_INIT,
    "struct_beside",
    "Flow-generated module: struct_beside",
    -1,
    struct_beside_methods
};

PyMODINIT_FUNC PyInit_struct_beside(void) {
    return PyModule_Create(&struct_beside_module);
}
