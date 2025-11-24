import org.yaml.snakeyaml.Yaml;
import java.io.FileInputStream;
import java.io.InputStream;
import java.util.Map;

public class BackupLauncher {

    public static void main(String[] args) {

        try {
            // 1 - Lendo o arquivo de configuração
            Yaml yaml = new Yaml();
            InputStream inputStream = new FileInputStream("config.yaml");
            Map<String, Object> config = yaml.load(inputStream);
            
            if (config == null) {
                System.out.println("ERRO: Arquivo config.yaml está vazio ou mal formatado!");
                return;
            }
            
            String sourceDir = config.get("source_dir").toString();
            String backupRoot = config.get("backup_root").toString();
            String retentionDays = config.get("retention_days").toString();

            System.out.println("Lendo configuração:");
            System.out.println("Origem:  " + sourceDir);
            System.out.println("Destino: " + backupRoot);
            System.out.println("Dias:    " + retentionDays);

            // 2 - Montando comando para executar o script
            ProcessBuilder pb = new ProcessBuilder(
                "cmd.exe",
                "/c",
                "backup.bat",
                sourceDir,
                backupRoot,
                retentionDays
            );

            pb.inheritIO(); // faz a saída do script aparecer no console

            // 3 - Rodando
            Process process = pb.start();
            int exitCode = process.waitFor();

            System.out.println("Script finalizado com código: " + exitCode);

        } catch (Exception e) {
            e.printStackTrace();
            System.out.println("Erro ao executar backup.");
        }
    }
}
