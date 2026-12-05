import kagglehub, shutil, os, glob

path = kagglehub.dataset_download("pavansubhasht/ibm-hr-analytics-attrition-dataset")
os.makedirs("data/raw", exist_ok=True)

csv = glob.glob(os.path.join(path, "*.csv"))[0]
shutil.copy(csv, "data/raw/WA_Fn-UseC_-HR-Employee-Attrition.csv")
print("Saved to data/raw/")