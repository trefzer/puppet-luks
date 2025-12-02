# 
# main luks class, mainly to set parameters via hiera.
# 
# @param crypttab_file
#   path to the cryptpath_file
# @param manage_crypttab_file
#   if we manage permissions and ensurance of
#   the cryptpath file.
#   Remark:  Even if set to false,
#   luks::device will manage content with file_line.
# @param crypttab_owner
#   owner of the crypttab file
# @param crypttab_group
#   group of the crypttab file
# @param crypttab_mode
#   mode of the crypttab file
# @param packages
#   packages to ensure
# @param cryptsetup_cmd
#   path to the cryptsetup command
# @param keydir
#   directory where to put keyfiles
# @param systemd_reload
#   default to true, to reload systemd when crypttab changes
#   to trigger the systemd generator
#   
class luks (
  Stdlib::Absolutepath $crypttab_file        = '/etc/crypttab',
  Boolean              $manage_crypttab_file = true,
  String[1]            $crypttab_owner       = 'root',
  String[1]            $crypttab_group       = 'root',
  String[1]            $crypttab_mode        = '0600',
  Array[String[1]]     $packages             = ['cryptsetup'],
  Stdlib::Absolutepath $cryptsetup_cmd       = '/sbin/cryptsetup',
  Stdlib::Absolutepath $keydir               = '/etc/cryptsetup-keys.d',
  Boolean              $systemd_reload       = true,
) {
  ensure_resource( 'package', $packages, { 'ensure' => 'present' })

  systemd::daemon_reload { 'luks-crypttab':
    enable => $systemd_reload,
  }

  @file { $keydir:
    ensure => 'directory',
    owner  => 'root',
    group  => 'root',
    mode   => '0750',
  }

  if $manage_crypttab_file {
    file { $crypttab_file:
      ensure => 'file',
      owner  => $crypttab_owner,
      group  => $crypttab_group,
      mode   => $crypttab_mode,
    }
  }
}
