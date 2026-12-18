# coding: utf-8
require 'spec_helper'

describe 'Routes for the blog' do
  it 'should redirect the contact page' do
    get '/blog/contact/'
    expect(response).to redirect_to('/en/contact')
  end

  it 'should redirect the about page' do
    get '/blog/about/'
    expect(response).to redirect_to('/en/about_us')
  end

  it 'should redirect the main blog page' do
    get '/blog/'
    expect(response).to redirect_to('http://blog.awesomefoundation.org')
  end

  it 'should redirect a specific blog page' do
    get '/blog/2012/01/01/post-name'
    expect(response).to redirect_to('http://blog.awesomefoundation.org/2012/01/01/post-name')
  end
end

describe 'Routes for submissions' do
  it 'should redirect the apply page' do
    get '/apply'
    expect(response).to redirect_to('/en/submissions/new')
  end
end

describe 'Language links' do
  it 'keeps the submission form path and treats routing options as query data' do
    get '/en/submissions/new?chapter=test'

    page = Capybara.string(response.body)
    expect(page).to have_link('Français', href: '/fr/submissions/new?chapter=test')
  end

  it 'adds a locale to an unprefixed submission form' do
    get '/submissions/new'

    expect(Capybara.string(response.body)).to have_link('Español', href: '/es/submissions/new')
  end

  it 'switches languages through the query on routes without a locale segment' do
    get '/passwords/new?locale=en'

    expect(Capybara.string(response.body)).to have_link('Français', href: '/passwords/new?locale=fr')
  end
end
