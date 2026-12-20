# RUN: %fish %s
set -l workspace_root (path resolve -- (status dirname)/../../)
source $workspace_root/share/functions/__fish_print_mounted.fish
mkdir -p umount-test/home/project
cd umount-test/home/project
set -gx HOME (path resolve -- ../)
set -l mounts $HOME/tmp/mymount $HOME/project/mymount $HOME/sibling /other/mount
echo tilde
__fish_print_mounted_for_token '~/tmp/' $mounts
# CHECK: tilde
# CHECK: ~/tmp/mymount
# CHECK: ~/project/mymount
# CHECK: ~/sibling
# CHECK: /other/mount
echo dot
__fish_print_mounted_for_token './my' $mounts
# CHECK: dot
# CHECK: {{.*}}/tmp/mymount
# CHECK: ./mymount
# CHECK: {{.*}}/sibling
# CHECK: /other/mount
echo plain
__fish_print_mounted_for_token my $mounts
# CHECK: plain
# CHECK: {{.*}}/tmp/mymount
# CHECK: mymount
# CHECK: {{.*}}/sibling
# CHECK: /other/mount
echo parent
__fish_print_mounted_for_token '../si' $mounts
# CHECK: parent
# CHECK: ../tmp/mymount
# CHECK: ../project/mymount
# CHECK: ../sibling
# CHECK: /other/mount
echo absolute
__fish_print_mounted_for_token /other/ $mounts
# CHECK: absolute
# CHECK: {{.*}}/tmp/mymount
# CHECK: {{.*}}/project/mymount
# CHECK: {{.*}}/sibling
# CHECK: /other/mount
echo empty
__fish_print_mounted_for_token '' $mounts
# CHECK: empty
# CHECK: {{.*}}/tmp/mymount
# CHECK: {{.*}}/project/mymount
# CHECK: {{.*}}/sibling
# CHECK: /other/mount
echo option-value
__fish_print_mounted_for_token '--mount=~/tmp/' $mounts
# CHECK: option-value
# CHECK: ~/tmp/mymount
# CHECK: ~/project/mymount
# CHECK: ~/sibling
# CHECK: /other/mount
