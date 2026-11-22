///|
async test "ServiceWorkerContainer skipped when missing" {
  let nav = @JsRuntime.global_this().get("navigator")
  if @JsRuntime.is_undefined(nav) ||
    @JsRuntime.is_undefined(nav.get("serviceWorker")) {
    ()
  } else {
    ignore(@ServiceWorker.controller())
    ignore(@ServiceWorker.register)
    ignore(@ServiceWorker.ready)
    ignore(@ServiceWorker.get_registration())
    ignore(@ServiceWorker.get_registrations())
    ignore(@ServiceWorker.ServiceWorkerRegistration::unregister)
    ignore(@ServiceWorker.ServiceWorkerRegistration::update)
    ignore(@ServiceWorker.ServiceWorkerRegistration::active)
    let _reg : @ServiceWorker.ServiceWorkerRegistration? = None
  }
}
