import flags.{type Flags, Flags}
import gleam/dynamic/decode.{type Decoder}
import gleam/json
import gleam/result
import gleam/uri.{type Uri}
import lustre
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import modem
import pages/count
import pages/home
import pages/not_found
import pages/room
import plinth/browser/document
import plinth/browser/element as browser_element
import route.{type Route}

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
  Model(flags: Flags, uri: Uri, route: Route, page: Page)
}

type Page {
  HomePage(page_model: home.Model)
  RoomPage(page_model: room.Model)
  NotFoundPage(page_model: not_found.Model)
  CountPage(page_model: count.Model)
}

type Msg {
  HomeMsg(page_msg: home.Msg)
  RoomMsg(page_msg: room.Msg)
  NotFoundMsg(page_msg: not_found.Msg)
  CountMsg(page_msg: count.Msg)
  CustNavigatedTo(route: Route)
}

fn flags_decoder() -> Decoder(Flags) {
  decode.success(Flags)
}

fn init(flags: Flags) -> #(Model, Effect(Msg)) {
  let #(uri, route) = route.initial_route()
  let #(page, page_effect) = init_route(flags, route)
  let model = Model(flags:, uri:, route:, page:)
  let route_effect =
    modem.init(fn(uri) {
      uri
      |> route.to_route
      |> CustNavigatedTo
    })

  let effect = effect.batch([page_effect, route_effect])

  #(model, effect)
}

fn init_route(flags: Flags, route: Route) -> #(Page, Effect(Msg)) {
  case route {
    route.Home -> {
      init_helper(flags, home.init, HomePage, HomeMsg)
    }

    route.Room -> {
      init_helper(flags, room.init, RoomPage, RoomMsg)
    }

    route.NotFound -> {
      init_helper(flags, not_found.init, NotFoundPage, NotFoundMsg)
    }

    route.Count -> {
      init_helper(flags, count.init, CountPage, CountMsg)
    }
  }
}

fn init_helper(
  flags: Flags,
  page_init: fn(Flags) -> #(page_model, Effect(page_msg)),
  page_constructor: fn(page_model) -> Page,
  msg_constructor: fn(page_msg) -> Msg,
) -> #(Page, Effect(Msg)) {
  let #(inner_model, inner_effect) = page_init(flags)
  let page = page_constructor(inner_model)
  let page_effect = effect.map(inner_effect, msg_constructor)

  #(page, page_effect)
}

fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case model.route, model.page, msg {
    _current_route, _page_model, CustNavigatedTo(route:) -> {
      let #(page, page_effect) = init_route(model.flags, route)
      let next_model = Model(..model, route:, page:)

      #(next_model, page_effect)
    }

    route.Home, HomePage(page_model:), HomeMsg(page_msg:) -> {
      update_page_helper(
        model,
        page_model,
        page_msg,
        home.update,
        HomePage,
        HomeMsg,
      )
    }

    route.Room, RoomPage(page_model:), RoomMsg(page_msg:) -> {
      update_page_helper(
        model,
        page_model,
        page_msg,
        room.update,
        RoomPage,
        RoomMsg,
      )
    }

    route.NotFound, NotFoundPage(page_model:), NotFoundMsg(page_msg:) -> {
      update_page_helper(
        model,
        page_model,
        page_msg,
        not_found.update,
        NotFoundPage,
        NotFoundMsg,
      )
    }

    route.Count, CountPage(page_model:), CountMsg(page_msg:) -> {
      update_page_helper(
        model,
        page_model,
        page_msg,
        count.update,
        CountPage,
        CountMsg,
      )
    }

    _, _, _ -> {
      #(model, effect.none())
    }
  }
}

fn update_page_helper(
  model: Model,
  page_model: page_model,
  page_msg: page_msg,
  page_update: fn(page_model, page_msg) -> #(page_model, Effect(page_msg)),
  page_constructor: fn(page_model) -> Page,
  msg_constructor: fn(page_msg) -> Msg,
) -> #(Model, Effect(Msg)) {
  let #(inner_model, inner_effect) = page_update(page_model, page_msg)
  let page_effect = effect.map(inner_effect, msg_constructor)
  let page = page_constructor(inner_model)
  let next_model = Model(..model, page:)

  #(next_model, page_effect)
}

fn view(model: Model) -> Element(Msg) {
  case model.page {
    HomePage(page_model:) -> {
      view_helper(page_model, home.view, HomeMsg)
    }

    RoomPage(page_model:) -> {
      view_helper(page_model, room.view, RoomMsg)
    }

    NotFoundPage(page_model:) -> {
      view_helper(page_model, not_found.view, NotFoundMsg)
    }

    CountPage(page_model:) -> {
      view_helper(page_model, count.view, CountMsg)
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
