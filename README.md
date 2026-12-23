# kino_ash

<!-- package-card:overview:start -->

Show an Ash resource as a table and forms in a Livebook cell, read-only or writing through your Ash actions. It draws the A2UI surface that ash_a2ui describes.

- **Status:** early. 0.x and git only. A small package, proven by its Elixir tests.
- **On the [spectrum](https://github.com/lukegalea/ash_enterprise/blob/main/docs/manifesto/08-models-observe-declarations-decide.md#the-spectrum):** underneath it: every rung uses this. It displays a declared surface and passes actions to Ash. It decides nothing.
- **Where it fits:** [the domain map](https://github.com/lukegalea/ash_enterprise/blob/main/docs/DOMAIN-MAP.md).

<!-- package-card:overview:end -->

## The idea in thirty seconds

Give a resource an `a2ui` section, then render it in a notebook cell. This is the resource from
[`notebooks/demo.livemd`](notebooks/demo.livemd):

```elixir
defmodule Demo.Minimal do
  use Ash.Resource,
    domain: Demo.Domain,
    data_layer: Ash.DataLayer.Ets,
    extensions: [AshA2ui]

  ets do
    # Shared, because interactive actions run in the kino's own process.
    private? false
  end

  attributes do
    uuid_primary_key :id
    attribute :name, :string, public?: true
  end

  actions do
    defaults [:read, :destroy, create: :*, update: :*]
  end

  a2ui do
    component :table do
      fields [:name]
    end

    component :form do
      fields [:name]
      create_action :create
    end
  end
end
```

```elixir
# A read-only surface
KinoAsh.render(Demo.Minimal)

# Interactive: Create and Edit run the resource's actions
KinoAsh.render(Demo.Minimal, live: true)
```

The notebook also shows the domain module, the seed records and the Ash setting a notebook has to set itself.

## Options

```elixir
# A resource, or a module that uses AshA2ui.Standalone
KinoAsh.render(MyApp.UI.TicketUI, actor: actor)

# Messages you have already encoded, or a builder the notebook supplies
KinoAsh.Surface.new(messages)
KinoAsh.Surface.new({MyApp.UI, :build_surface, [actor: actor]})
```

**Authorisation differs between the two kinds.** A read-only render passes its options to
`AshA2ui.Info.build_surface/2`, which authorises the read by default. An interactive kino (`live: true`)
defaults `authorize?` to **false**, for the first read and for every action. Pass `authorize?: true` with an
`actor:` to enforce your policies.

The server rejects an action the surface does not offer, whatever the browser sends. Rows get View and Edit buttons
only when the surface also declares a form.

`export: true`, the default, saves a digest of the surface in the `.livemd` file: surface id, catalog id,
protocol version, component count and message kinds. It holds no record data. `export: false` saves nothing.

## Installation

Not yet on Hex. In a notebook:

```elixir
Mix.install([
  {:kino_ash, github: "lukegalea/kino_ash"}
])
```

In a `mix.exs` the entry is the same, `{:kino_ash, github: "lukegalea/kino_ash"}`.

- `kino_ash` pins `ash_a2ui` to one commit, the one its committed browser bundle was built against. A project
  that also depends on `ash_a2ui` has to add `override: true` to its own entry. It then runs a different
  `ash_a2ui` from the bundle, which nobody has checked.
- The pinned `ash_a2ui` declares Elixir `~> 1.20`. This package's own `mix.exs` says `~> 1.15` and its CI runs
  Elixir 1.18 with OTP 27.
- No database is needed. A resource that has policies needs a SAT solver such as `simple_sat`.
- Node is not needed: the JavaScript bundle is committed.

## Works with

<!-- package-card:works-with:start -->

| With | You get | How it arrives | Where they join |
|---|---|---|---|
| `ash_a2ui` | A resource's a2ui section shown in a notebook, with actions handled by the same handler a Phoenix app uses. | required dependency | [code](lib/kino_ash/interactive.ex) |
| `kino` | The surface as a Livebook output, static or live. | required dependency | [code](lib/kino_ash/surface.ex) |

<!-- package-card:works-with:end -->

## What it adds

<!-- package-card:surfaces:start -->

| Surface | Kind |
|---|---|
| [`KinoAsh.render/2`](lib/kino_ash.ex) | function: a resource or UI module to a kino |
| [`KinoAsh.Surface`](lib/kino_ash/surface.ex) | static kino, from encoded messages |
| [`KinoAsh.Interactive`](lib/kino_ash/interactive.ex) | live kino that runs actions |

<!-- package-card:surfaces:end -->

## See it working

<!-- package-card:journeys:start -->

![A Livebook cell running KinoAsh.render shows a card titled Minimal with a Create button and three named rows, each with View and Edit buttons](notebooks/demo-livebook.png)

![The interactive cell with its create form open above the table, the name field filled in](notebooks/demo-livebook-interactive-create.png)

![The interactive cell after writing: the message Updated successfully above a table of four rows](notebooks/demo-livebook-interactive.png)

A worked example that CI runs: [`test/kino_ash/interactive_test.exs`](test/kino_ash/interactive_test.exs).

<!-- package-card:journeys:end -->

## What it does not do

<!-- package-card:limits:start -->

- An interactive kino does not authorise by default. Pass `authorize?: true` and an `actor:`.
- The actor and tenant are fixed when the cell runs. Everyone viewing the notebook acts as that actor.
- No test drives a browser. CI runs the Elixir tests, and the screenshots are not regenerated.
- The `ash_a2ui` version is pinned by the package, and moves only when the bundle is rebuilt and re-vendored.

<!-- package-card:limits:end -->

## Guides

- [Demo notebook](notebooks/demo.livemd): define a resource, seed it, render it read-only and interactive.
- [ash_a2ui](https://github.com/lukegalea/ash_a2ui): the `a2ui` section and what a surface can hold.

## Development

```sh
mix deps.get
mix test
```

To rebuild the JavaScript bundle (Node 24 or later):

```sh
cd assets/a2ui_surface
npm install
npm run build   # writes lib/assets/a2ui_surface/build/
```

The `@a2ui` packages are vendored tarballs under `assets/a2ui_surface/vendor/a2ui/`, built by `build.sh` from the
`zod4` branch of [lukegalea/a2ui](https://github.com/lukegalea/a2ui), a fork that runs on zod 4
([upstream pull request](https://github.com/a2ui-project/a2ui/pull/4884)). The script's header gives the commit,
the reason and the way back to npm releases. When you change the `ash_a2ui` pin, copy its `priv/js` files into
`assets/a2ui_surface/vendor/` again, so that the server and the browser stay a matched pair.

## Licence

MIT. See [LICENSE](LICENSE).
