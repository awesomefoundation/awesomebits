# Keep Markdown labels in English for reusable LLM prompts across locales. Preserve submitted text verbatim.
class ProjectMarkdownExport
  def initialize(projects, view, filters)
    @projects = projects
    @filters = filters
    @view = view
  end

  def each
    return enum_for(:each) unless block_given?

    yield @view.render(partial: "projects/export_header", formats: [:md], locals: @filters)
    @projects.reorder(nil).preload(:chapter, :photos).find_in_batches(order: :desc, batch_size: 100) do |batch|
      yield @view.render(partial: "projects/application", formats: [:md], collection: batch, as: :project)
    end
  end
end
