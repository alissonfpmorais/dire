import gleam/dynamic/decode.{type Decoder}
import gleam/json
import gleam/result
import lustre
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import modem
import pages/error
import pages/home
import plinth/browser/document
import plinth/browser/element as browser_element
import route.{type Route}
import shared.{type Flags, type Shared, Flags, Shared}

pub fn main() -> Nil {
  let assert Ok(flags_str) =
    "#flags"
    |> document.query_selector()
    |> result.map(browser_element.inner_text)

  let flags =
    flags_str
    |> json.parse(flags_decoder())
    |> result.unwrap(Flags)

  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", flags)

  Nil
}

type Model {
  Model(shared: Shared, route: Route, page: Page)
}

type Page {
  HomePage(page_model: home.Model)
  ErrorPage(page_model: error.Model)
}

type Msg {
  HomeMsg(page_msg: home.Msg)
  ErrorMsg(page_msg: error.Msg)
  CustNavigatedTo(route: Route)
}

fn flags_decoder() -> Decoder(Flags) {
  decode.success(Flags)
}

fn init(flags: Flags) -> #(Model, Effect(Msg)) {
  let shared = Shared(flags:)
  let route = route.initial_route()
  let #(page, page_effect) = init_route(shared, route)
  let model = Model(shared:, route:, page:)
  let route_effect =
    modem.init(fn(uri) {
      uri
      |> route.to_route
      |> CustNavigatedTo
    })

  let effect = effect.batch([page_effect, route_effect])

  #(model, effect)
}

fn init_route(shared: Shared, route: Route) -> #(Page, Effect(Msg)) {
  case route {
    route.Home -> {
      init_helper(shared, home.init, HomePage, HomeMsg)
    }

    route.NotFound -> {
      init_helper(shared, error.init, ErrorPage, ErrorMsg)
    }
  }
}

fn init_helper(
  shared: Shared,
  page_init: fn(Shared) -> #(page_model, Effect(page_msg)),
  page_constructor: fn(page_model) -> Page,
  msg_constructor: fn(page_msg) -> Msg,
) -> #(Page, Effect(Msg)) {
  let #(page_inner_model, page_inner_effect) = page_init(shared)
  let page = page_constructor(page_inner_model)
  let page_effect = effect.map(page_inner_effect, msg_constructor)

  #(page, page_effect)
}

fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case model.route, model.page, msg {
    _current_route, _page_model, CustNavigatedTo(route:) -> {
      let #(page, page_effect) = init_route(model.shared, route)
      let next_model = Model(..model, route:, page:)

      #(next_model, page_effect)
    }

    route.Home, HomePage(page_model:), HomeMsg(page_msg:) -> {
      let #(page, page_effect) =
        update_page_helper(page_model, page_msg, home.update, HomePage, HomeMsg)
      let next_model = Model(..model, page:)

      #(next_model, page_effect)
    }

    route.NotFound, ErrorPage(page_model:), ErrorMsg(page_msg:) -> {
      let #(page, page_effect) =
        update_page_helper(
          page_model,
          page_msg,
          error.update,
          ErrorPage,
          ErrorMsg,
        )

      let next_model = Model(..model, page:)

      #(next_model, page_effect)
    }

    _, _, _ -> {
      #(model, effect.none())
    }
  }
}

fn update_page_helper(
  page_model: page_model,
  page_msg: page_msg,
  page_update: fn(page_model, page_msg) -> #(page_model, Effect(page_msg)),
  page_constructor: fn(page_model) -> Page,
  msg_constructor: fn(page_msg) -> Msg,
) -> #(Page, Effect(Msg)) {
  let #(page_inner_model, page_inner_effect) = page_update(page_model, page_msg)
  let page_effect = effect.map(page_inner_effect, msg_constructor)
  let page = page_constructor(page_inner_model)

  #(page, page_effect)
}

fn view(model: Model) -> Element(Msg) {
  case model.page {
    HomePage(page_model:) -> {
      view_helper(page_model, home.view, HomeMsg)
    }

    ErrorPage(page_model:) -> {
      view_helper(page_model, error.view, ErrorMsg)
    }
  }
}

fn view_helper(
  page_model: page_model,
  page_view: fn(page_model) -> Element(page_msg),
  msg_constructor: fn(page_msg) -> Msg,
) -> Element(Msg) {
  page_model
  |> page_view()
  |> element.map(msg_constructor)
}
