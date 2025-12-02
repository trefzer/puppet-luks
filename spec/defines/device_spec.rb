# frozen_string_literal: true

require 'spec_helper'

describe 'luks::device' do
  let :default_params do
    { ensure_crypttab: 'present', }
  end

  shared_examples 'luks::device shared examples' do
    it { is_expected.to compile.with_all_deps }

    it { is_expected.to contain_class('luks') }

    it {
      case params[:ensure_crypttab]
      when 'absent'
        is_expected.to contain_file_line("crypttab: #{title}")
          .with_ensure('absent')
          .with_path('/etc/crypttab')
          .with_match("^#{params[:cryptname]} ")
          .with_line('')
          .with_notify(['Systemd::Daemon_reload[luks-crypttab]'])
      when 'present'
        is_expected.to contain_file_line("crypttab: #{title}")
          .with_ensure('present')
          .with_path('/etc/crypttab')
          .with_match("^#{params[:cryptname]} ")
          .with_line(%r{^#{params[:cryptname]}})
          .with_notify(['Systemd::Daemon_reload[luks-crypttab]'])
        if params[:ensure_service]
          is_expected.to contain_service(params[:cryptname])
            .with_ensure('running')
            .with_subscribe(['Systemd::Daemon_reload[luks-crypttab]'])
        else
          is_expected.not_to contain_service(params[:cryptname])
        end

      when 'noop'
        is_expected.to contain_file_line("crypttab: #{title}")
          .with_ensure('present')
          .with_path('/etc/crypttab')
          .with_match("^#{params[:cryptname]} ")
          .with_line(%r{^#{params[:cryptname]}})
          .with_noop(true)
      end
    }

    it {
      if params[:type] == 'luks'
        is_expected.to contain_exec("luks::device: formating #{title}")
          .with_command(%r{^/sbin/cryptsetup luksFormat})
          .with_unless(%r{^/sbin/cryptsetup isLuks #{params[:device]}})
      end
    }
  end

  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      context 'whith defaults' do
        let(:title) { 'testdevice' }
        let :params do
          default_params.merge({
                                 device: '/dev/xyz42',
                                 cryptname: 'testdevice',
                               })
        end

        it_behaves_like 'luks::device shared examples'
      end

      context 'whith crypttab to absent' do
        let(:title) { 'test-device' }
        let :params do
          default_params.merge({
                                 device: '/dev/xyz42',
                                 ensure_crypttab: 'absent',
                                 cryptname: 'anothercryptname',
                               })
        end

        it_behaves_like 'luks::device shared examples'
      end

      context 'whith crypttab to noop' do
        let(:title) { 'test-device' }
        let :params do
          default_params.merge({
                                 device: '/dev/xyz42',
                                 ensure_crypttab: 'noop',
                                 cryptname: 'cryptname',
                               })
        end

        it_behaves_like 'luks::device shared examples'
      end
    end
  end
end
