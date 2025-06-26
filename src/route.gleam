import gleam/result
import gleam/uri.{type Uri}
import modem

pub type Route {
  Home
  NotFound
}

pub fn initial_route() -> Route {
  modem.initial_uri()
  |> result.map(to_route)
  |> result.unwrap(NotFound)
}

pub fn to_route(uri: Uri) -> Route {
  case uri.path_segments(uri.path) {
    [] | [""] -> Home
    _ -> NotFound
  }
}

pub fn to_str(route: Route) -> String {
  case route {
    Home -> ""
    NotFound -> "/not_found"
  }
}
