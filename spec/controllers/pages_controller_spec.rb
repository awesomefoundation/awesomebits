require 'spec_helper'

describe HighVoltage::PagesController, '#show' do
  render_views

  %w(about_us faq start_a_chapter).each do |page|
    %w(bg en es fr hy pt ru).each do |locale|
      context "on GET to /#{locale}/#{page}" do
        before do
          get :show, params: { id: page, locale: locale }
        end

        it { is_expected.to respond_with(:success) }
        it { is_expected.to render_template(page) }
      end
    end
  end

  context 'when a DMCA policy is configured' do
    around do |example|
      original_url = ENV['DMCA_URL']
      ENV['DMCA_URL'] = 'https://example.org/dmca'
      example.run
    ensure
      ENV['DMCA_URL'] = original_url
    end

    I18n.available_locales.each do |locale|
      it "links to the policy on /#{locale}/about_us" do
        get :show, params: { id: 'about_us', locale: locale }

        expect(Capybara.string(response.body)).to have_link(href: ENV['DMCA_URL'], text: /DMCA/)
      end
    end
  end
end
