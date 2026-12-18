require 'spec_helper'
require 'generators/bootstrap/themed/themed_generator'

describe Bootstrap::Generators::ThemedGenerator do
  let(:engine) { :erb }

  before do
    column = Struct.new(:name, :type)
    columns = { "id" => :integer, "title" => :string, "description" => :text, "priority" => :integer,
                "completed" => :boolean, "due" => :date }.map { |name, type| column.new(name, type) }

    stub_const("ActiveRecord", Module.new)
    stub_const("ActiveRecord::StatementInvalid", Class.new(StandardError))
    stub_const("Task", Class.new do
      extend ActiveModel::Naming
      define_singleton_method(:name) { "Task" }
      define_singleton_method(:columns) { columns }
    end)
    stub_rails_application(engine)
  end

  def view(name)
    read_destination("app/views/tasks/#{name}.html.#{engine}")
  end

  %i[erb haml slim].each do |template_engine|
    context "with #{template_engine}" do
      let(:engine) { template_engine }

      it "picks a form field for each column type" do
        run_generator(described_class, %w[Tasks])

        # Rails 8 renamed text_area and check_box.
        expect(view("_form")).to match(/f\.text_field :title\b/)
          .and match(/f\.text_?area :description\b/)
          .and match(/f\.number_field :priority\b/)
          .and match(/f\.date_field :due\b/)
          .and match(/f\.check_?box :completed\b/)
      end

      it "writes checkboxes with Bootstrap's form-check markup" do
        run_generator(described_class, %w[Tasks])

        expect(view("_form")).to match(/mb-3[ .]form-check\b/)
          .and match(/f\.check_?box :completed, .*form-check-input/)
          .and match(/f\.label :completed, .*form-check-label/)
        expect(view("_form")).not_to match(/:completed, .*form-control/)
      end

      it "doesn't make fields required" do
        run_generator(described_class, %w[Tasks])

        expect(view("_form")).not_to include("required")
      end

      it "deletes with a form, which works without rails-ujs" do
        run_generator(described_class, %w[Tasks])

        %w[index show].each do |name|
          expect(view(name)).to match(/button_to t\('\.destroy'/).and include(":turbo_confirm =>")
          expect(view(name)).not_to match(/link_to t\('\.destroy'/)
          expect(view(name)).not_to include(":confirm =>")
        end
      end

      it "leaves error messages to simple_form" do
        stub_const("SimpleForm::FormBuilder", Class.new)
        run_generator(described_class, %w[Tasks])

        expect(view("_form")).to include("simple_form_for @task", "f.input :completed")
        expect(view("_form")).not_to include("error_span")
      end
    end
  end
end
