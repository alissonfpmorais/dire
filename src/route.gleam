import gleam/uri.{type Uri}
import modem

pub type Route {
  Home
  Room
  NotFound
}

pub fn initial_route() -> #(Uri, Route) {
  let assert Ok(uri) = modem.initial_uri()
  let route = to_route(uri)

  #(uri, route)
}

pub fn to_route(uri: Uri) -> Route {
  case uri.path_segments(uri.path) {
    [] | [""] -> Home
    ["room"] -> Room
    _ -> NotFound
  }
}

pub fn to_str(route: Route) -> String {
  case route {
    Home -> ""
    Room -> "/room"
    NotFound -> "/not_found"
  }
}
