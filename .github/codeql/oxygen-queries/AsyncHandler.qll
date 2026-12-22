/**
 * Enseña a CodeQL que `asyncHandler(fn)` (paquete express-async-handler)
 * devuelve un manejador de Express que ejecuta `fn`.
 *
 * Sin esto, CodeQL no reconoce `fn` como manejador de ruta: `req.body`,
 * `req.params`, etc. no se consideran datos del usuario y las consultas de
 * flujo (inyección NoSQL, XSS...) no encuentran nada.
 */

import javascript

/** Una llamada `asyncHandler(fn)`. */
class AsyncHandlerCall extends Http::RouteHandlerCandidateContainer::Range, DataFlow::CallNode {
  AsyncHandlerCall() { this = DataFlow::moduleImport("express-async-handler").getACall() }

  override DataFlow::SourceNode getRouteHandler(DataFlow::SourceNode access) {
    access = this and
    result = this.getArgument(0).getALocalSource()
  }
}
