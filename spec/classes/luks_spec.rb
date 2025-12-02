# frozen_string_literal: true

require 'spec_helper'

describe 'luks' do
  let :default_params do
    {
      crypttab_file: '/etc/crypttab',
      manage_crypttab_file: true,
      crypttab_owner: 'root',
      crypttab_group: 'root',
      crypttab_mode: '0600',
      packages: ['cryptsetup'],
      cryptsetup_cmd: '/sbin/cryptsetup',
      keydir: '/etc/cryptsetup-keys.d',
      systemd_reload: true,

    }
  end

  shared_examples 'luks shared examples' do
    it { is_expected.to compile.with_all_deps }

    it {
      params[:packages].each do |package|
        is_expected.to contain_package(package)
          .with_ensure('present')
      end
    }

    it {
      is_expected.to contain_systemd__daemon_reload('luks-crypttab')
        .with_enable(params[:systemd_reload])
    }

    it {
      if params[:manage_crypttab_file]
        is_expected.to contain_file(params[:crypttab_file])
          .with_ensure('file')
          .with_owner(params[:crypttab_owner])
          .with_group(params[:crypttab_owner])
          .with_mode(params[:crypttab_mode])
      end
    }
  end

  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      context 'with defaults' do
        let :params do
          default_params
        end

        it_behaves_like 'luks shared examples'
      end

      context 'with non defaults' do
        let :params do
          default_params.merge(
            packages: %w[blah fasel],
            crypttab_file: '/tmp/crypttab',
            systemd_reload: false
          )
        end

        it_behaves_like 'luks shared examples'
      end
    end
  end
end
