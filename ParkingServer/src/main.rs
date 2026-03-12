use axum::{routing::get, Json, Router};
use serde::{Deserialize, Serialize};
use std::{
    net::SocketAddr,
    sync::{Arc, Mutex},
    time::Duration,
};

#[derive(Serialize, Clone)]
#[serde(rename_all = "camelCase")]
struct ParkingSpace {
    id: u32,
    number: u32,
    status: ParkingState,
}

#[derive(Serialize, Clone)]
#[serde(rename_all = "lowercase")]
enum ParkingState {
    Available,
    Occupied,
}

#[derive(Deserialize)]
struct ArduinoPayload {
    sensors: Vec<SensorReading>,
}

#[derive(Deserialize)]
struct SensorReading {
    id: u32,
    occupied: bool,
}

type SharedState = Arc<Mutex<Vec<ParkingSpace>>>;

fn default_spaces() -> Vec<ParkingSpace> {
    (1..=3)
        .map(|i| ParkingSpace {
            id: i,
            number: i,
            status: ParkingState::Available,
        })
        .collect()
}

async fn get_parking_spaces(
    axum::extract::State(state): axum::extract::State<SharedState>,
) -> Json<Vec<ParkingSpace>> {
    Json(state.lock().unwrap().clone())
}

fn find_arduino_port() -> Option<String> {
    let ports = serialport::available_ports().ok()?;

    for port in ports {
        let name = port.port_name.clone();
        if let serialport::SerialPortType::UsbPort(info) = port.port_type {
            let manufacturer = info.manufacturer.unwrap_or_default().to_lowercase();
            let product = info.product.unwrap_or_default().to_lowercase();

            let is_arduino = manufacturer.contains("arduino")
                || product.contains("arduino")
                || manufacturer.contains("wch")
                || product.contains("ch340")
                || product.contains("ch341")
                || manufacturer.contains("silicon")
                || product.contains("cp210");

            if is_arduino {
                println!("Found Arduino on port: {}", name);
                return Some(name);
            }
        }
    }
    None
}

fn read_serial(state: SharedState) {
    let port_name = loop {
        match find_arduino_port() {
            Some(name) => break name,
            None => {
                println!("No Arduino found, retrying in 2s...");
                println!(
                    "Available ports: {:?}",
                    serialport::available_ports()
                        .unwrap_or_default()
                        .iter()
                        .map(|p| &p.port_name)
                        .collect::<Vec<_>>()
                );
                std::thread::sleep(Duration::from_secs(2));
            }
        }
    };

    let mut port = match serialport::new(&port_name, 9600)
        .timeout(Duration::from_millis(2000))
        .open()
    {
        Ok(p) => {
            println!("Connected to Arduino on {}", port_name);
            p
        }
        Err(e) => {
            println!("Failed to open {}: {}, retrying in 2s...", port_name, e);
            std::thread::sleep(Duration::from_secs(2));
            return read_serial(state);
        }
    };

    let mut buffer = String::new();
    let mut byte_buf = [0u8; 1];

    loop {
        match port.read(&mut byte_buf) {
            Ok(1) => {
                let ch = byte_buf[0] as char;
                if ch == '\n' {
                    if let Ok(payload) = serde_json::from_str::<ArduinoPayload>(&buffer) {
                        let mut spaces = state.lock().unwrap();
                        for sensor in &payload.sensors {
                            if let Some(space) = spaces.iter_mut().find(|s| s.id == sensor.id) {
                                space.status = if sensor.occupied {
                                    ParkingState::Occupied
                                } else {
                                    ParkingState::Available
                                };
                            }
                        }
                    }
                    buffer.clear();
                } else {
                    buffer.push(ch);
                }
            }
            Err(e) if e.kind() == std::io::ErrorKind::TimedOut => continue,
            Err(e) => {
                println!("Serial error: {}, reconnecting in 2s...", e);
                std::thread::sleep(Duration::from_secs(2));
                return read_serial(state);
            }
            _ => continue,
        }
    }
}

#[tokio::main]
async fn main() {
    let state: SharedState = Arc::new(Mutex::new(default_spaces()));

    let serial_state = state.clone();
    std::thread::spawn(move || {
        read_serial(serial_state);
    });

    let app = Router::new()
        .route("/parking-spaces", get(get_parking_spaces))
        .with_state(state);

    let addr = SocketAddr::from(([0, 0, 0, 0], 42069));
    println!("Server running on http://{}", addr);
    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();
    axum::serve(listener, app).await.unwrap();
}