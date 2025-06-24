import gleam/dynamic/decode.{type Decoder}
import gleam/json
import gleam/result
import lustre
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import pages/error
import pages/home
import plinth/browser/document
import plinth/browser/element as browser_element

pub fn main() -> Nil {
  let assert Ok(flags_str) =
    "#flags"
    |> document.query_selector()
    |> result.map(browser_element.inner_text)

  let flags =
    flags_str
    |> json.parse(flags_decoder())
    |> result.unwrap(ErrorFlags(page_flags: Nil))

  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", flags)

  Nil
}

pub type Flags {
  HomeFlags(page_flags: home.Flags)
  ErrorFlags(page_flags: Nil)
}

pub type Model {
  HomeModel(page_model: home.Model)
  ErrorModel(page_model: error.Model)
}

pub type Msg {
  HomeMsg(page_msg: home.Msg)
  ErrorMsg(page_msg: error.Msg)
}

pub fn flags_decoder() -> Decoder(Flags) {
  use path_segments <- decode.field("path_segments", decode.list(decode.string))
  use flags <- page_flags_decoder("page_flags", path_segments)
  decode.success(flags)
}

fn page_flags_decoder(
  field_name: String,
  path_segments: List(String),
  next: fn(Flags) -> Decoder(final),
) -> Decoder(final) {
  case path_segments {
    [] -> {
      use page_flags <- decode.field(field_name, home.flags_decoder())
      next(HomeFlags(page_flags:))
    }

    _ -> next(ErrorFlags(page_flags: Nil))
  }
}

fn init(flags: Flags) -> #(Model, Effect(Msg)) {
  case flags {
    HomeFlags(page_flags) -> {
      init_helper(page_flags, home.init, HomeModel, HomeMsg)
    }

    ErrorFlags(page_flags) -> {
      init_helper(page_flags, error.init, ErrorModel, ErrorMsg)
    }
  }
}

fn init_helper(
  page_flags: page_flags,
  page_init: fn(page_flags) -> #(page_model, Effect(page_msg)),
  model_constructor: fn(page_model) -> Model,
  msg_constructor: fn(page_msg) -> Msg,
) -> #(Model, Effect(Msg)) {
  let #(page_model, page_effect) = page_init(page_flags)
  let model = model_constructor(page_model)
  let effect = effect.map(page_effect, msg_constructor)

  #(model, effect)
}

fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case model, msg {
    HomeModel(page_model:), HomeMsg(page_msg:) -> {
      update_helper(page_model, page_msg, home.update, HomeModel, HomeMsg)
    }

    ErrorModel(page_model:), ErrorMsg(page_msg:) -> {
      update_helper(page_model, page_msg, error.update, ErrorModel, ErrorMsg)
    }

    _, _ -> {
      let #(page_model, page_effect) = error.init(Nil)
      let model = ErrorModel(page_model:)
      let effect = effect.map(page_effect, ErrorMsg)

      #(model, effect)
    }
  }
}

fn update_helper(
  page_model: page_model,
  page_msg: page_msg,
  page_update: fn(page_model, page_msg) -> #(page_model, Effect(page_msg)),
  model_constructor: fn(page_model) -> Model,
  msg_constructor: fn(page_msg) -> Msg,
) -> #(Model, Effect(Msg)) {
  let #(page_model, page_effect) = page_update(page_model, page_msg)
  let model = model_constructor(page_model)
  let effect = effect.map(page_effect, msg_constructor)

  #(model, effect)
}

fn view(model: Model) -> Element(Msg) {
  case model {
    HomeModel(page_model:) -> {
      view_helper(page_model, home.view, HomeMsg)
    }

    ErrorModel(page_model:) -> {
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
