require "spec_helper"

describe ProjectsController, "project exports" do
  render_views
  let(:chapter) { FactoryBot.create(:chapter, time_zone: "America/New_York") }
  let(:admin) { FactoryBot.create(:admin) }

  def download(format, **filters)
    get :index, params: { chapter_id: chapter, locale: "en" }.merge(filters), format: format
    expect(response).to be_successful
    response.body
  end

  it "uses file extensions and preserves the filters for both export scopes" do
    sign_in_as admin
    get :index, params: { chapter_id: chapter, start: "2026-12-01" }

    filters = { "start" => "2026-12-01" }
    document = Nokogiri::HTML(response.body)
    %w[csv md].each do |extension|
      links = document.css("a[href*='projects.#{extension}?']")
      queries = links.map { |link| Rack::Utils.parse_query(URI(link["href"]).query) }
      expect(queries).to match_array([filters, filters.merge("export_all" => "true")])
    end
  end

  [:csv, :md].each do |format|
    context "as #{format}" do
      def exported_ids(format, **filters)
        body = download(format, **filters)
        if format == :csv
          CSV.parse(body, headers: true)["id"].map(&:to_i)
        else
          body.scan(/^- Project ID: (\d+)/).flatten.map(&:to_i)
        end
      end

      it "names downloads using the chapter's local time and export scope" do
        sign_in_as admin
        Timecop.freeze(Time.utc(2026, 12, 15, 2, 5)) do
          download(format)
          expect(response.headers["Content-Disposition"]).to include("attachment", "202612142105-#{chapter.slug}-export.#{format}")

          download(format, export_all: true)
          expect(response.headers["Content-Disposition"]).to include("202612142105-all-chapters-export.#{format}")
        end
      end

      it "keeps trustees in their chapter even with export_all" do
        user = FactoryBot.create(:user)
        FactoryBot.create(:role, user: user, chapter: chapter)
        sign_in_as user
        local = FactoryBot.create(:project, chapter: chapter)
        FactoryBot.create(:project)
        expect(exported_ids(format, export_all: true)).to eq([local.id])
      end

      it "excludes spam and pending review but includes hidden legitimate applications" do
        sign_in_as admin
        local = FactoryBot.create(:project, chapter: chapter)
        legit = FactoryBot.create(:project, hidden_at: Time.current, hidden_reason: "Duplicate")
        FactoryBot.create(:project_moderation, project: legit, status: :confirmed_legit)
        %i[unreviewed suspected confirmed_spam].each do |status|
          FactoryBot.create(:project_moderation, project: FactoryBot.create(:project, chapter: chapter), status: status)
        end
        expect(exported_ids(format)).to eq([local.id])
        expect(exported_ids(format, export_all: true)).to match_array([local.id, legit.id])
      end

      it "combines date, search, funded and personal shortlist filters across chapters" do
        sign_in_as admin
        other = FactoryBot.create(:chapter)
        FactoryBot.create(:role, user: admin, chapter: other)
        attrs = { chapter: other, title: "Orchard", funded_on: Date.current, created_at: 2.days.ago }
        match = FactoryBot.create(:project, **attrs)
        FactoryBot.create(:project, **attrs)
        [match, FactoryBot.create(:project, **attrs, title: "Playground"),
         FactoryBot.create(:project, **attrs, funded_on: nil),
         FactoryBot.create(:project, **attrs, created_at: 7.days.ago)].each do |project|
          FactoryBot.create(:vote, project: project, user: admin, chapter: other)
        end
        expect(exported_ids(format, export_all: true, q: "Orchard", short_list: "on",
          funded: "1", start: 4.days.ago.to_date.iso8601, page: 2)).to eq([match.id])
      end
    end
  end

  describe "Markdown" do
    before { sign_in_as admin }

    it "supports the .markdown alias and downloads an empty document when no applications match" do
      body = download(:markdown)
      expect(response.media_type).to eq("text/markdown")
      expect(response.headers["Content-Disposition"]).to include("-#{chapter.slug}-export.md")
      expect(body).to include("Scope: #{chapter.name}")
      expect(body).not_to include("Start date:", "End date:", "Search:", "Funded only", "My shortlist", "Review URL:")
    end

    it "keeps labels in English and preserves submitted text across locales" do
      FactoryBot.create(:project, about_project: "Un jardín comunitario", extra_question_1: "¿Dónde?", extra_answer_1: "En Madrid")
      body = download(:md, locale: "es", export_all: true)
      expect(body).to include("Scope: All chapters", "About the project", "Un jardín comunitario", "¿Dónde?", "En Madrid")
    end

    it "lists only the supplied filters under the heading" do
      body = download(:md, export_all: true, start: "2024-03-10", end: "", q: "  Arts & crafts  ",
        funded: "1", short_list: "on")
      expect(body).to start_with("# Project Applications")
      expect(body).to include("Scope: All chapters", "Search: Arts & crafts", "Funded only",
        "My shortlist", "Start date: 2024-03-10")
      expect(body).not_to include("End date:")
    end

    it "exports every matching project once across batches" do
      attributes = { chapter_id: chapter.id, created_at: 1.day.ago }
      projects = Project.insert_all!(105.times.map { |n| attributes.merge(title: "Project #{n}") })
      ids = download(:md).scan(/^- Project ID: (\d+)/).flatten.map(&:to_i)
      expect(ids).to match_array(projects.rows.flatten)
    end

    it "links to each review and only funded public pages, with chapter-local timestamps" do
      submitted = Time.utc(2024, 7, 1, 12)
      local = FactoryBot.create(:project, chapter: chapter, title: "Garden", created_at: submitted)
      west = FactoryBot.create(:chapter, time_zone: "America/Los_Angeles")
      winner = FactoryBot.create(:project, chapter: west, created_at: submitted, funded_on: Date.new(2024, 8, 1),
        hidden_at: Time.utc(2024, 12, 1, 12), hidden_reason: "Duplicate")
      body = download(:md, export_all: true)
      expect(body).to include("## Garden\n", "Submitted: 2024-07-01T08:00:00-04:00",
        "Submitted: 2024-07-01T05:00:00-07:00", "Funded: 2024-08-01",
        "Hidden at: 2024-12-01T04:00:00-08:00", "Hidden reason: Duplicate")
      [local, winner].each do |project|
        expect(body).to include("Review URL: <http://test.host/en/chapters/#{project.chapter.to_param}/projects/#{project.to_param}>\n")
      end
      expect(body.lines.grep(/Public URL/)).to eq(["- Public URL: <http://test.host/en/projects/#{winner.to_param}>\n"])
    end

    it "preserves applicant details, answers and ordered original uploads" do
      project = FactoryBot.create(:project, chapter: chapter, phone: "555-1234", rss_feed_url: "https://example.org/feed",
        about_project: "One & <two>\n\n**Three**", extra_question_1: "Why?", extra_answer_1: "Because",
        extra_answer_2: "Legacy answer", extra_question_3: "Where?")
      photo = FactoryBot.create(:s3_photo, project: project, image: FakeData.fixture_file("1.JPG"), sort_order: 2)
      pdf = FactoryBot.create(:s3_photo, project: project, image: FakeData.fixture_file("1.pdf"), sort_order: 1, caption: "Budget")
      body = download(:md)
      expect(body).to include(project.name, project.phone, project.email, project.url, project.rss_feed_url,
        project.about_project, project.about_me, project.use_for_money, "Why?", "Because", "Where?", "Not answered",
        "1.pdf", pdf.url, "Budget", "1.JPG", photo.url)
      expect(body.index(pdf.url)).to be < body.index(photo.url)
      expect(body).not_to include("Legacy answer", "Hidden at", "Hidden reason", "Public URL")
    end
  end
end
