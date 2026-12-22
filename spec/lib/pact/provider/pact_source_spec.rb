require 'pact/provider/pact_source'
require 'pact/provider/pact_uri'

module Pact
  module Provider
    describe PactSource do
      let(:pact_uri) { PactURI.new('http://pact') }
      let(:pact_json) { { consumer: { name: 'Foo' }, provider: { name: 'Bar' } }.to_json }

      subject { PactSource.new(pact_uri) }

      before do
        allow(Pact::PactFile).to receive(:read).with('http://pact', anything).and_return(pact_json)
      end

      describe "#pact_hash" do
        it "returns the parsed pact" do
          expect(subject.pact_hash).to eq 'consumer' => { 'name' => 'Foo' }, 'provider' => { 'name' => 'Bar' }
        end

        context "when the pact is nested too deeply" do
          let(:pact_json) { '[' * 60 + ']' * 60 }

          it "raises an error" do
            expect { subject.pact_hash }.to raise_error JSON::NestingError
          end
        end
      end
    end
  end
end
