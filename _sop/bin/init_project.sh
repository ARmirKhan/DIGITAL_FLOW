# $1: absolute directory to git source
# $2: absolute directory to workdir
my_current_dir=`pwd`
mkdir -p $2
cd $2
ln -sf $1 project
ln -sf project/sop/makefile/Makefile
source project/sop/scripts/setup.sh

make create_vcs_filelist module=avs_top use_mda=1

export vlogan_filelist=$PROJECT_TEST/avs_top_vlogan_filelist
export vhdlan_filelist=$PROJECT_TEST/avs_top_vhdlan_filelist

echo "--------------------------------------------------"
echo "vlogan filelist: $vlogan_filelist"
echo "vhdlan filelist: $vhdlan_filelist"
echo "--------------------------------------------------"

cd $my_current_dir
