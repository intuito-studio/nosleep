import CoreGraphics

/// The mascots that ship with NoSleep, all original characters. The cat is the
/// default and the one the icon and the home page draw. The rest are in the
/// same terms as a mascot file (Resources/MascotKit/GUIDE.md), so anything
/// they can do, an imported one can too.
extension Mascot {
    public static let builtIn: [Mascot] = [
        cat, dog, dinosaur, person, bunny, owl, fizzle, glitch, widget, orbit, sprout,
    ]

    public static let cat = Mascot(
        id: "cat", name: "Cat",
        head: path("M0 120 L12 116 C12 70 28 10 42 0 C54 8 66 36 80 46 C102 36 128 36 150 46 C164 36 176 8 188 0 C202 10 218 70 218 116 L230 120 C226 172 178 200 115 200 C52 200 4 172 0 120 Z"),
        eyes: Eyes(left: CGPoint(x: 70, y: 107), right: CGPoint(x: 160, y: 107),
                   radii: CGSize(width: 29, height: 45), shape: .round, pupil: .slit),
        colors: Colors(body: 0x4a3726, shade: 0x24190f, eyes: 0xffd13d, pupils: 0x120c07),
        paws: .paw, tail: .slim
    )

    public static let dog = Mascot(
        id: "dog", name: "Dog",
        head: path("M115 38 C92 38 72 42 56 50 C36 34 8 52 4 92 C1 122 6 146 22 150 C24 150 26 149 28 148 C38 182 70 200 115 200 C160 200 192 182 202 148 C204 149 206 150 208 150 C224 146 229 122 226 92 C222 52 194 34 174 50 C158 42 138 38 115 38 Z"),
        eyes: Eyes(left: CGPoint(x: 77, y: 116), right: CGPoint(x: 153, y: 116),
                   radii: CGSize(width: 21, height: 26), shape: .round, pupil: .round),
        colors: Colors(body: 0xf2b266, shade: 0xc9782f, eyes: 0x8a4a1c, pupils: 0x22110a),
        markings: [
            Marking(path: path("M115 38 C103 38 100 50 102 72 C104 96 96 116 82 128 C62 142 60 170 74 190 C90 204 140 204 156 190 C170 170 168 142 148 128 C134 116 126 96 128 72 C130 50 127 38 115 38 Z"), color: 0xfff6e6, fade: 0xffe9cc),
            Marking(path: path("M58 49 C36 34 8 52 4 92 C1 122 6 146 22 150 C40 152 46 124 48 102 C49 82 52 64 62 52 Z"), color: 0xa85a24, fade: 0x7a3c14),
            Marking(path: path("M 172 49 C 194 34 222 52 226 92 C 229 122 224 146 208 150 C 190 152 184 124 182 102 C 181 82 178 64 168 52 Z"), color: 0xa85a24, fade: 0x7a3c14),
            Marking(path: path("M113.5 50.8 C114.3 55.1 101.7 61 85.4 63.9 C69.1 66.8 55.2 65.6 54.5 61.2 C53.7 56.9 66.3 51 82.6 48.1 C98.9 45.2 112.8 46.4 113.5 50.8 Z"), color: 0xffffff, opacity: 0.3, blur: 9),
            Marking(path: path("M84.7 77.8 C85.4 80.5 82 83.6 77.2 84.9 C72.4 86.1 67.9 84.9 67.3 82.2 C66.6 79.5 70 76.4 74.8 75.1 C79.6 73.9 84.1 75.1 84.7 77.8 Z"), color: 0xfff1d8, opacity: 0.9),
            Marking(path: path("M162.7 82.2 C162.1 84.9 157.6 86.1 152.8 84.9 C148 83.6 144.6 80.5 145.3 77.8 C145.9 75.1 150.4 73.9 155.2 75.1 C160 76.4 163.4 79.5 162.7 82.2 Z"), color: 0xfff1d8, opacity: 0.9),
            Marking(path: path("M67 146 C67 151.5 59.4 156 50 156 C40.6 156 33 151.5 33 146 C33 140.5 40.6 136 50 136 C59.4 136 67 140.5 67 146 Z"), color: 0xff8f6b, opacity: 0.5, blur: 4),
            Marking(path: path("M197 146 C197 151.5 189.4 156 180 156 C170.6 156 163 151.5 163 146 C163 140.5 170.6 136 180 136 C189.4 136 197 140.5 197 146 Z"), color: 0xff8f6b, opacity: 0.5, blur: 4),
            Marking(path: path("M60 54 C52 68 49 84 48 102 C46 120 43 136 34 146 M170 54 C178 68 181 84 182 102 C184 120 187 136 196 146"), color: 0x6b3310, line: 5, menuBar: true),
            Marking(path: path("M106 153 C106 170 124 170 124 153 Z"), color: 0xff7d86, fade: 0xf05f72),
            Marking(path: path("M98 134 C98 126 132 126 132 134 C132 143 122 149 115 149 C108 149 98 143 98 134 Z"), color: 0x3a1d12, menuBar: true),
            Marking(path: path("M114 131.3 C114.1 132.4 112 133.6 109.3 134 C106.5 134.4 104.2 133.8 104 132.7 C103.9 131.6 106 130.4 108.7 130 C111.5 129.6 113.8 130.2 114 131.3 Z"), color: 0xffffff, opacity: 0.55),
            Marking(path: path("M99 152 C101 160 113 160 115 151 C117 160 129 160 131 152"), color: 0x3a1d12, line: 4.5),
        ],
        paws: .paw, tail: .slim
    )

    public static let dinosaur = Mascot(
        id: "dinosaur", name: "Dinosaur",
        head: path("M115 8 C104 8 98 22 96 40 C92 28 80 18 70 24 C62 29 62 44 64 54 C56 46 44 42 37 49 C31 56 33 68 37 78 C20 94 11 114 11 136 C11 178 56 200 115 200 C174 200 219 178 219 136 C219 114 210 94 193 78 C197 68 199 56 193 49 C186 42 174 46 166 54 C168 44 168 29 160 24 C150 18 138 28 134 40 C132 22 126 8 115 8 Z"),
        eyes: Eyes(left: CGPoint(x: 70, y: 114), right: CGPoint(x: 160, y: 114),
                   radii: CGSize(width: 22, height: 27), shape: .round, pupil: .round),
        colors: Colors(body: 0x74d99a, shade: 0x1f9a7a, eyes: 0xffd95a, pupils: 0x12332c),
        markings: [
            Marking(path: path("M115 8 C104 8 98 22 96 44 L134 44 C132 22 126 8 115 8 Z"), color: 0xffb46b, fade: 0xff8a4c),
            Marking(path: path("M96 44 C92 28 80 18 70 24 C62 29 62 44 64 58 Z M64 56 C56 46 44 42 37 49 C31 56 33 68 37 82 Z"), color: 0xffb46b, fade: 0xff8a4c),
            Marking(path: path("M 134 44 C 138 28 150 18 160 24 C 168 29 168 44 166 58 Z M 166 56 C 174 46 186 42 193 49 C 199 56 197 68 193 82 Z"), color: 0xffb46b, fade: 0xff8a4c),
            Marking(path: path("M37 84 C52 58 78 42 115 42 C152 42 178 58 193 84"), color: 0x1f9a7a, line: 5, opacity: 0.25, blur: 4),
            Marking(path: path("M125.5 56.1 C126.3 61 112.1 67.6 93.6 70.9 C75.1 74.1 59.4 72.8 58.5 67.9 C57.7 63 71.9 56.4 90.4 53.1 C108.9 49.9 124.6 51.2 125.5 56.1 Z"), color: 0xffffff, opacity: 0.4, blur: 9),
            Marking(path: path("M187 172 C187 193 154.8 210 115 210 C75.2 210 43 193 43 172 C43 151 75.2 134 115 134 C154.8 134 187 151 187 172 Z"), color: 0xd9f8c9, fade: 0xb5ecb4, opacity: 0.95),
            Marking(path: path("M107.5 144.7 C107 147.2 105 148.9 103 148.5 C101.1 148.1 100 145.7 100.5 143.3 C101 140.8 103 139.1 105 139.5 C106.9 139.9 108 142.3 107.5 144.7 Z"), color: 0x14614f, menuBar: true),
            Marking(path: path("M129.5 143.3 C130 145.7 128.9 148.1 127 148.5 C125 148.9 123 147.2 122.5 144.7 C122 142.3 123.1 139.9 125 139.5 C127 139.1 129 140.8 129.5 143.3 Z"), color: 0x14614f, menuBar: true),
            Marking(path: path("M59 146 C59 151.5 51.4 156 42 156 C32.6 156 25 151.5 25 146 C25 140.5 32.6 136 42 136 C51.4 136 59 140.5 59 146 Z"), color: 0xff9d7a, opacity: 0.65, blur: 4),
            Marking(path: path("M205 146 C205 151.5 197.4 156 188 156 C178.6 156 171 151.5 171 146 C171 140.5 178.6 136 188 136 C197.4 136 205 140.5 205 146 Z"), color: 0xff9d7a, opacity: 0.65, blur: 4),
            Marking(path: path("M88 156 C100 168 130 168 142 156"), color: 0x14614f, line: 4.5, menuBar: true),
            Marking(path: path("M129 163 L133 172 L138 160 Z"), color: 0xffffff),
            Marking(path: path("M53 78 C53 80.2 50.8 82 48 82 C45.2 82 43 80.2 43 78 C43 75.8 45.2 74 48 74 C50.8 74 53 75.8 53 78 Z M64.5 68 C64.5 69.7 62.9 71 61 71 C59.1 71 57.5 69.7 57.5 68 C57.5 66.3 59.1 65 61 65 C62.9 65 64.5 66.3 64.5 68 Z M187 78 C187 80.2 184.8 82 182 82 C179.2 82 177 80.2 177 78 C177 75.8 179.2 74 182 74 C184.8 74 187 75.8 187 78 Z M172.5 68 C172.5 69.7 170.9 71 169 71 C167.1 71 165.5 69.7 165.5 68 C165.5 66.3 167.1 65 169 65 C170.9 65 172.5 66.3 172.5 68 Z"), color: 0x1f9a7a, opacity: 0.55),
        ],
        paws: .claw, tail: .tapered
    )

    public static let person = Mascot(
        id: "person", name: "Person",
        head: path("M115 20 C56 16 14 56 12 116 C10 150 14 176 30 190 C44 198 76 200 115 200 C154 200 186 198 200 190 C216 176 220 150 218 116 C216 56 174 16 115 20 Z"),
        eyes: Eyes(left: CGPoint(x: 78, y: 122), right: CGPoint(x: 152, y: 122),
                   radii: CGSize(width: 20, height: 25), shape: .round, pupil: .round),
        colors: Colors(body: 0x5b3a4e, shade: 0x2d1b30, eyes: 0x8b5236, pupils: 0x23120f, paws: 0xf6b592),
        markings: [
            Marking(path: path("M36 118 C36 100 42 88 50 82 C84 84 116 72 134 52 C146 70 164 80 180 82 C188 88 194 100 194 118 C194 168 160 194 115 194 C70 194 36 168 36 118 Z"), color: 0xffd9bd, fade: 0xf6b592),
            Marking(path: path("M44 90 C84 92 118 80 136 58 C148 76 166 86 186 90"), color: 0xa8583c, line: 9, opacity: 0.28, blur: 4),
            Marking(path: path("M44 62 C58 44 76 35 98 32"), color: 0xd79ab8, line: 9, opacity: 0.5, blur: 4),
            Marking(path: path("M48 84 C84 86 116 74 134 54 C146 72 164 82 182 84"), color: 0x4b2f43, line: 5, menuBar: true),
            Marking(path: path("M66 92 C72 88 82 88 88 91 M142 91 C148 88 158 88 164 92"), color: 0x5b3a4e, line: 4.5),
            Marking(path: path("M71 150 C71 155.5 63.4 160 54 160 C44.6 160 37 155.5 37 150 C37 144.5 44.6 140 54 140 C63.4 140 71 144.5 71 150 Z"), color: 0xff7f73, opacity: 0.55, blur: 4),
            Marking(path: path("M193 150 C193 155.5 185.4 160 176 160 C166.6 160 159 155.5 159 150 C159 144.5 166.6 140 176 140 C185.4 140 193 144.5 193 150 Z"), color: 0xff7f73, opacity: 0.55, blur: 4),
            Marking(path: path("M119 139 C119 140.4 117.2 141.5 115 141.5 C112.8 141.5 111 140.4 111 139 C111 137.6 112.8 136.5 115 136.5 C117.2 136.5 119 137.6 119 139 Z"), color: 0xe08c6c, opacity: 0.8),
            Marking(path: path("M104 149 C108.4 158.3 121.6 158.3 126 149"), color: 0x8a3b36, line: 4.8),
        ],
        paws: .hand, tail: .none
    )

    public static let bunny = Mascot(
        id: "bunny", name: "Bunny",
        head: path("M115 74 C106 74 98 75 92 77 C92 50 88 4 68 3 C46 2 44 50 56 92 C28 104 13 122 13 144 C13 182 58 200 115 200 C172 200 217 182 217 144 C217 122 202 104 176 92 C182 76 184 66 186 60 C196 68 204 84 214 82 C226 78 214 40 194 24 C174 10 150 22 140 77 C132 75 124 74 115 74 Z"),
        eyes: Eyes(left: CGPoint(x: 74, y: 130), right: CGPoint(x: 156, y: 130),
                   radii: CGSize(width: 21, height: 25), shape: .round, pupil: .round),
        colors: Colors(body: 0xfff4f1, shade: 0xe3bfd0, eyes: 0xc2456f, pupils: 0x3a1026),
        markings: [
            Marking(path: path("M82 82 C82 54 80 16 69 15 C56 15 57 54 66 88 Z"), color: 0xffb3c4, fade: 0xff93ae),
            Marking(path: path("M150 78 C156 44 168 26 184 32 C180 48 172 66 166 86 Z"), color: 0xffb3c4, fade: 0xff93ae),
            Marking(path: path("M186 60 C196 68 204 84 214 82 C226 78 214 40 194 24 C190 36 188 48 186 60 Z"), color: 0xf3cfdb, fade: 0xe6b4c7),
            Marking(path: path("M165 172 C165 187.5 142.6 200 115 200 C87.4 200 65 187.5 65 172 C65 156.5 87.4 144 115 144 C142.6 144 165 156.5 165 172 Z"), color: 0xffffff, opacity: 0.75, blur: 6),
            Marking(path: path("M59 154 C59 159.5 51.4 164 42 164 C32.6 164 25 159.5 25 154 C25 148.5 32.6 144 42 144 C51.4 144 59 148.5 59 154 Z"), color: 0xff7f9f, opacity: 0.6, blur: 4),
            Marking(path: path("M205 154 C205 159.5 197.4 164 188 164 C178.6 164 171 159.5 171 154 C171 148.5 178.6 144 188 144 C197.4 144 205 148.5 205 154 Z"), color: 0xff7f9f, opacity: 0.6, blur: 4),
            Marking(path: path("M107 144 C111 140 119 140 123 144 C122 151 117 153 115 153 C113 153 108 151 107 144 Z"), color: 0xef5f86, menuBar: true),
            Marking(path: path("M109 161 L121 161 L121 168 C121 171 116 171 115 169 C114 171 109 171 109 168 Z"), color: 0xffffff),
            Marking(path: path("M101 156 C102 165 113 165 115 156 C117 165 128 165 129 156"), color: 0x8a3a58, line: 4),
        ],
        paws: .mitten, tail: .none
    )

    public static let owl = Mascot(
        id: "owl", name: "Owl",
        head: path("M115 42 C94 42 80 40 66 32 C52 24 38 12 26 14 C18 16 24 40 26 62 C14 82 10 106 11 130 C12 178 58 200 115 200 C172 200 218 178 219 130 C220 106 216 82 204 62 C206 40 212 16 204 14 C192 12 178 24 164 32 C150 40 136 42 115 42 Z"),
        eyes: Eyes(left: CGPoint(x: 72, y: 108), right: CGPoint(x: 158, y: 108),
                   radii: CGSize(width: 29, height: 31), shape: .round, pupil: .round),
        colors: Colors(body: 0x8c7ae6, shade: 0x43318f, eyes: 0xffb52e, pupils: 0x1d1240),
        markings: [
            Marking(path: path("M26 14 C38 12 52 24 66 32 C54 38 40 48 30 60 C24 40 18 16 26 14 Z"), color: 0x5f4cc0, fade: 0x7664d6),
            Marking(path: path("M204 14 C192 12 178 24 164 32 C176 38 190 48 200 60 C206 40 212 16 204 14 Z"), color: 0x5f4cc0, fade: 0x7664d6),
            Marking(path: path("M133.5 46.1 C134.1 49.4 119.5 54.6 101 57.9 C82.5 61.2 67.1 61.2 66.5 57.9 C65.9 54.6 80.5 49.4 99 46.1 C117.5 42.8 132.9 42.8 133.5 46.1 Z"), color: 0xffffff, opacity: 0.35, blur: 9),
            Marking(path: path("M115 78 C104 58 78 52 56 60 C30 70 20 98 26 124 C32 152 62 164 88 158 C102 155 111 148 115 142 C119 148 128 155 142 158 C168 164 198 152 204 124 C210 98 200 70 174 60 C152 52 126 58 115 78 Z"), color: 0xfff0dc, fade: 0xffd9c0),
            Marking(path: path("M112 108 C112 131.2 94.1 150 72 150 C49.9 150 32 131.2 32 108 C32 84.8 49.9 66 72 66 C94.1 66 112 84.8 112 108 Z M198 108 C198 131.2 180.1 150 158 150 C135.9 150 118 131.2 118 108 C118 84.8 135.9 66 158 66 C180.1 66 198 84.8 198 108 Z"), color: 0xffc18f, opacity: 0.5, blur: 6),
            Marking(path: path("M115 126 C106 128 103 134 105 141 C107 149 112 154 115 158 C118 154 123 149 125 141 C127 134 124 128 115 126 Z"), color: 0xff9a3d, fade: 0xf0701f, menuBar: true),
        ],
        paws: .claw, tail: .none
    )

    public static let fizzle = Mascot(
        id: "fizzle", name: "Fizzle",
        head: path("M115 36 C104 30 100 14 112 8 C126 2 140 12 134 24 C158 20 176 36 176 54 C200 52 216 74 208 94 C226 108 226 140 208 152 C210 180 184 196 158 190 C146 202 126 202 115 196 C104 202 84 202 72 190 C46 196 20 180 22 152 C4 140 4 108 22 94 C14 74 30 52 54 54 C58 38 86 24 115 36 Z"),
        eyes: Eyes(left: CGPoint(x: 74, y: 116), right: CGPoint(x: 156, y: 116),
                   radii: CGSize(width: 22, height: 27), shape: .round, pupil: .round),
        colors: Colors(body: 0xa9b8ff, shade: 0x5a55d6, eyes: 0x45e0e6, pupils: 0x141a52),
        markings: [
            Marking(path: path("M54 54 C48 58 46 64 47 70 M176 54 C182 58 184 64 183 70 M22 94 C27 98 33 99 38 98 M208 94 C203 98 197 99 192 98"), color: 0x5a55d6, line: 5, opacity: 0.4, blur: 1.5),
            Marking(path: path("M117.5 46.4 C118.4 51.3 105 57.8 87.6 60.9 C70.2 63.9 55.3 62.5 54.5 57.6 C53.6 52.7 67 46.2 84.4 43.1 C101.8 40.1 116.7 41.5 117.5 46.4 Z"), color: 0xffffff, opacity: 0.55, blur: 9),
            Marking(path: path("M47.5 76.5 C49.2 79.4 46.3 84.2 41 87.2 C35.7 90.2 30.1 90.4 28.5 87.5 C26.8 84.6 29.7 79.8 35 76.8 C40.3 73.8 45.9 73.6 47.5 76.5 Z"), color: 0xffffff, opacity: 0.4, blur: 4),
            Marking(path: path("M115 56 C117 68 121 72 133 74 C121 76 117 80 115 92 C113 80 109 76 97 74 C109 72 113 68 115 56 Z"), color: 0xfff3a8, fade: 0xffd764, menuBar: true),
            Marking(path: path("M59 146 C59 151.5 51.4 156 42 156 C32.6 156 25 151.5 25 146 C25 140.5 32.6 136 42 136 C51.4 136 59 140.5 59 146 Z"), color: 0xff8fd0, opacity: 0.7, blur: 4),
            Marking(path: path("M205 146 C205 151.5 197.4 156 188 156 C178.6 156 171 151.5 171 146 C171 140.5 178.6 136 188 136 C197.4 136 205 140.5 205 146 Z"), color: 0xff8fd0, opacity: 0.7, blur: 4),
            Marking(path: path("M103 142 C104 162 126 162 127 142 Z"), color: 0x2a2170, menuBar: true),
            Marking(path: path("M108 153 C111 149 119 149 122 153 C118 158 112 158 108 153 Z"), color: 0xff86b6),
        ],
        paws: .mitten, tail: .none
    )

    public static let glitch = Mascot(
        id: "glitch", name: "Glitch",
        head: path("M60 44 L60 24 C60 18 56 14 50 14 L40 14 C34 14 30 18 30 24 L30 62 C18 82 12 106 12 130 C12 178 58 200 115 200 C172 200 218 178 218 130 C218 112 214 96 206 82 L192 82 L192 66 L176 66 L176 50 L160 50 L160 42 C132 36 90 34 60 44 Z M192 34 L202 34 C204.2 34 206 35.8 206 38 L206 48 C206 50.2 204.2 52 202 52 L192 52 C189.8 52 188 50.2 188 48 L188 38 C188 35.8 189.8 34 192 34 Z M212 54 L219 54 C220.7 54 222 55.3 222 57 L222 64 C222 65.7 220.7 67 219 67 L212 67 C210.3 67 209 65.7 209 64 L209 57 C209 55.3 210.3 54 212 54 Z M214.5 22 L219.5 22 C220.9 22 222 23.1 222 24.5 L222 29.5 C222 30.9 220.9 32 219.5 32 L214.5 32 C213.1 32 212 30.9 212 29.5 L212 24.5 C212 23.1 213.1 22 214.5 22 Z"),
        eyes: Eyes(left: CGPoint(x: 74, y: 118), right: CGPoint(x: 156, y: 118),
                   radii: CGSize(width: 23, height: 25), shape: .square, pupil: .square),
        colors: Colors(body: 0xd47bf0, shade: 0x6a2bb8, eyes: 0xb6ff4a, pupils: 0x25083f),
        markings: [
            Marking(path: path("M35 14 L55 14 C57.8 14 60 16.2 60 19 L60 23 C60 25.8 57.8 28 55 28 L35 28 C32.2 28 30 25.8 30 23 L30 19 C30 16.2 32.2 14 35 14 Z"), color: 0xffc65c, fade: 0xff9f45),
            Marking(path: path("M192 34 L202 34 C204.2 34 206 35.8 206 38 L206 48 C206 50.2 204.2 52 202 52 L192 52 C189.8 52 188 50.2 188 48 L188 38 C188 35.8 189.8 34 192 34 Z"), color: 0xffc65c),
            Marking(path: path("M212 54 L219 54 C220.7 54 222 55.3 222 57 L222 64 C222 65.7 220.7 67 219 67 L212 67 C210.3 67 209 65.7 209 64 L209 57 C209 55.3 210.3 54 212 54 Z"), color: 0x5ce9ff),
            Marking(path: path("M214.5 22 L219.5 22 C220.9 22 222 23.1 222 24.5 L222 29.5 C222 30.9 220.9 32 219.5 32 L214.5 32 C213.1 32 212 30.9 212 29.5 L212 24.5 C212 23.1 213.1 22 214.5 22 Z"), color: 0xff7fc4),
            Marking(path: path("M131.5 51.7 C132.2 56.1 117 62.4 97.4 65.9 C77.8 69.3 61.3 68.6 60.5 64.3 C59.8 59.9 75 53.6 94.6 50.1 C114.2 46.7 130.7 47.4 131.5 51.7 Z"), color: 0xffffff, opacity: 0.4, blur: 9),
            Marking(path: path("M10 86 L36 86 C37.1 86 38 86.9 38 88 L38 93 C38 94.1 37.1 95 36 95 L10 95 C8.9 95 8 94.1 8 93 L8 88 C8 86.9 8.9 86 10 86 Z M202 100 L220 100 C221.1 100 222 100.9 222 102 L222 107 C222 108.1 221.1 109 220 109 L202 109 C200.9 109 200 108.1 200 107 L200 102 C200 100.9 200.9 100 202 100 Z M10 160 L32 160 C33.1 160 34 160.9 34 162 L34 166 C34 167.1 33.1 168 32 168 L10 168 C8.9 168 8 167.1 8 166 L8 162 C8 160.9 8.9 160 10 160 Z"), color: 0x5ce9ff, opacity: 0.8),
            Marking(path: path("M101 62 L107 62 C108.7 62 110 63.3 110 65 L110 71 C110 72.7 108.7 74 107 74 L101 74 C99.3 74 98 72.7 98 71 L98 65 C98 63.3 99.3 62 101 62 Z M115 76 L121 76 C122.7 76 124 77.3 124 79 L124 85 C124 86.7 122.7 88 121 88 L115 88 C113.3 88 112 86.7 112 85 L112 79 C112 77.3 113.3 76 115 76 Z M129 62 L135 62 C136.7 62 138 63.3 138 65 L138 71 C138 72.7 136.7 74 135 74 L129 74 C127.3 74 126 72.7 126 71 L126 65 C126 63.3 127.3 62 129 62 Z"), color: 0x8d3fd6, opacity: 0.55),
            Marking(path: path("M36 146 L42 146 C43.1 146 44 146.9 44 148 L44 152 C44 153.1 43.1 154 42 154 L36 154 C34.9 154 34 153.1 34 152 L34 148 C34 146.9 34.9 146 36 146 Z"), color: 0xff7fc4, opacity: 0.9),
            Marking(path: path("M50 146 L56 146 C57.1 146 58 146.9 58 148 L58 152 C58 153.1 57.1 154 56 154 L50 154 C48.9 154 48 153.1 48 152 L48 148 C48 146.9 48.9 146 50 146 Z"), color: 0xff7fc4, opacity: 0.9),
            Marking(path: path("M174 146 L180 146 C181.1 146 182 146.9 182 148 L182 152 C182 153.1 181.1 154 180 154 L174 154 C172.9 154 172 153.1 172 152 L172 148 C172 146.9 172.9 146 174 146 Z"), color: 0xff7fc4, opacity: 0.9),
            Marking(path: path("M188 146 L194 146 C195.1 146 196 146.9 196 148 L196 152 C196 153.1 195.1 154 194 154 L188 154 C186.9 154 186 153.1 186 152 L186 148 C186 146.9 186.9 146 188 146 Z"), color: 0xff7fc4, opacity: 0.9),
            Marking(path: path("M88 148 L142 148 L142 157 L133 157 L133 166 L97 166 L97 157 L88 157 Z"), color: 0x25083f, menuBar: true),
            Marking(path: path("M94 148 L103 148 L103 157 L94 157 Z M127 148 L136 148 L136 157 L127 157 Z"), color: 0xffffff),
        ],
        paws: .claw, tail: .tapered
    )

    public static let widget = Mascot(
        id: "widget", name: "Widget",
        head: path("M115 4 C104 4 97 11 97 20 C97 28 102 33 109 35 L109 46 L66 46 C38 46 24 62 23 90 C12 90 3 98 3 112 C3 128 3 142 12 146 C16 148 20 148 23 148 C24 184 42 200 72 200 L115 200 L158 200 C188 200 206 184 207 148 C210 148 214 148 218 146 C227 142 227 128 227 112 C227 98 218 90 207 90 C206 62 192 46 164 46 L121 46 L121 35 C128 33 133 28 133 20 C133 11 126 4 115 4 Z"),
        eyes: Eyes(left: CGPoint(x: 80, y: 114), right: CGPoint(x: 150, y: 114),
                   radii: CGSize(width: 17, height: 22), shape: .round, pupil: .none),
        colors: Colors(body: 0xfff1dc, shade: 0xe0a98c, eyes: 0x5ff0ff, pupils: 0x1b2145),
        markings: [
            Marking(path: path("M133 20 C133 29.4 124.9 37 115 37 C105.1 37 97 29.4 97 20 C97 10.6 105.1 3 115 3 C124.9 3 133 10.6 133 20 Z"), color: 0xff9470, fade: 0xf2603f),
            Marking(path: path("M114.4 11.5 C115.4 13.5 113.7 16.2 110.7 17.6 C107.7 19 104.5 18.5 103.6 16.5 C102.6 14.5 104.3 11.8 107.3 10.4 C110.3 9 113.5 9.5 114.4 11.5 Z"), color: 0xffffff, opacity: 0.7),
            Marking(path: path("M6 88 L15 88 C19.4 88 23 91.6 23 96 L23 142 C23 146.4 19.4 150 15 150 L6 150 C1.6 150 -2 146.4 -2 142 L-2 96 C-2 91.6 1.6 88 6 88 Z"), color: 0xff9470, fade: 0xe6613f),
            Marking(path: path("M215 88 L224 88 C228.4 88 232 91.6 232 96 L232 142 C232 146.4 228.4 150 224 150 L215 150 C210.6 150 207 146.4 207 142 L207 96 C207 91.6 210.6 88 215 88 Z"), color: 0xff9470, fade: 0xe6613f),
            Marking(path: path("M113.5 52.1 C114.1 55.4 99.5 60.6 81 63.9 C62.5 67.2 47.1 67.2 46.5 63.9 C45.9 60.6 60.5 55.4 79 52.1 C97.5 48.8 112.9 48.8 113.5 52.1 Z"), color: 0xffffff, opacity: 0.8, blur: 9),
            Marking(path: path("M76 70 L154 70 C175 70 192 87 192 108 L192 124 C192 145 175 162 154 162 L76 162 C55 162 38 145 38 124 L38 108 C38 87 55 70 76 70 Z"), color: 0x33406b, fade: 0x1b2145),
            Marking(path: path("M58 88 C66 78 80 76 98 76"), color: 0x8fa4e6, line: 7, opacity: 0.45, blur: 3),
            Marking(path: path("M68 138 C68 141.3 63.5 144 58 144 C52.5 144 48 141.3 48 138 C48 134.7 52.5 132 58 132 C63.5 132 68 134.7 68 138 Z"), color: 0xff7f9f, opacity: 0.75, blur: 3),
            Marking(path: path("M182 138 C182 141.3 177.5 144 172 144 C166.5 144 162 141.3 162 138 C162 134.7 166.5 132 172 132 C177.5 132 182 134.7 182 138 Z"), color: 0xff7f9f, opacity: 0.75, blur: 3),
            Marking(path: path("M103 138 C107 147 123 147 127 138"), color: 0x5ff0ff, line: 5, menuBar: true),
        ],
        paws: .mitten, tail: .none
    )

    public static let orbit = Mascot(
        id: "orbit", name: "Orbit",
        head: path("M201 106 C201 153.5 162.5 192 115 192 C67.5 192 29 153.5 29 106 C29 58.5 67.5 20 115 20 C162.5 20 201 58.5 201 106 Z M227.6 124.2 C229.8 137.8 181.1 156.8 118.9 166.7 C56.7 176.5 4.6 173.5 2.4 159.8 C0.2 146.2 48.9 127.2 111.1 117.3 C173.3 107.5 225.4 110.5 227.6 124.2 Z"),
        eyes: Eyes(left: CGPoint(x: 80, y: 98), right: CGPoint(x: 150, y: 98),
                   radii: CGSize(width: 21, height: 25), shape: .round, pupil: .round),
        colors: Colors(body: 0x6fe0d2, shade: 0x1c6f9c, eyes: 0xffe27a, pupils: 0x0c2b45),
        markings: [
            Marking(path: path("M20 74 C70 58 120 90 210 60 L210 78 C130 104 80 74 20 92 Z"), color: 0xb8f7e4, opacity: 0.45),
            Marking(path: path("M30 48 C80 40 140 56 200 36"), color: 0xb8f7e4, line: 9, opacity: 0.35),
            Marking(path: path("M159.4 51.4 C158.1 55.1 152.8 56.5 147.6 54.6 C142.4 52.7 139.3 48.2 140.6 44.6 C141.9 40.9 147.2 39.5 152.4 41.4 C157.6 43.3 160.7 47.8 159.4 51.4 Z"), color: 0x2c8fae, opacity: 0.5),
            Marking(path: path("M172.7 65.7 C171.9 67.8 169.2 68.7 166.6 67.8 C164 66.8 162.5 64.4 163.3 62.3 C164.1 60.2 166.8 59.3 169.4 60.2 C172 61.2 173.5 63.6 172.7 65.7 Z"), color: 0x2c8fae, opacity: 0.5),
            Marking(path: path("M113.5 34.8 C114.5 40.2 102.1 47 85.7 49.8 C69.4 52.7 55.4 50.6 54.5 45.2 C53.5 39.8 65.9 33 82.3 30.2 C98.6 27.3 112.6 29.4 113.5 34.8 Z"), color: 0xffffff, opacity: 0.55, blur: 9),
            Marking(path: path("M69 126 C69 131.5 61.4 136 52 136 C42.6 136 35 131.5 35 126 C35 120.5 42.6 116 52 116 C61.4 116 69 120.5 69 126 Z"), color: 0xff8f8f, opacity: 0.65, blur: 4),
            Marking(path: path("M195 126 C195 131.5 187.4 136 178 136 C168.6 136 161 131.5 161 126 C161 120.5 168.6 116 178 116 C187.4 116 195 120.5 195 126 Z"), color: 0xff8f8f, opacity: 0.65, blur: 4),
            Marking(path: path("M106 123 C109.6 130.7 120.4 130.7 124 123"), color: 0x0c2b45, line: 4.8),
            Marking(path: path("M3 160 C-2 146 30 136 34 134 C44 172 186 156 196 108 C214 106 226 114 228 124 C232 146 178 168 112 170 C60 172 8 172 3 160 Z"), color: 0xffcf7a, fade: 0xff9d5c),
            Marking(path: path("M14 157 C50 168 190 158 218 125"), color: 0xfff0c2, line: 5, opacity: 0.85, menuBar: true),
        ],
        paws: .mitten, tail: .none
    )

    public static let sprout = Mascot(
        id: "sprout", name: "Sprout",
        head: path("M115 40 C108 16 80 4 40 8 C36 32 56 58 104 58 C48 62 14 96 13 138 C13 180 58 200 115 200 C172 200 217 180 217 138 C216 96 182 62 126 58 C174 58 194 32 190 8 C150 4 122 16 115 40 Z"),
        eyes: Eyes(left: CGPoint(x: 73, y: 124), right: CGPoint(x: 157, y: 124),
                   radii: CGSize(width: 22, height: 27), shape: .round, pupil: .round),
        colors: Colors(body: 0xe9f7a6, shade: 0x8fce5a, eyes: 0x3d8b3d, pupils: 0x12301b),
        markings: [
            Marking(path: path("M115 44 C108 16 80 4 40 8 C36 32 56 58 106 60 L124 60 C174 58 194 32 190 8 C150 4 122 16 115 44 Z"), color: 0x5fd07a, fade: 0x239a5b),
            Marking(path: path("M54 18 C76 24 96 36 111 54 M176 18 C154 24 134 36 119 54"), color: 0xc5f5b0, line: 4, opacity: 0.85),
            Marking(path: path("M115 58 L115 66"), color: 0x239a5b, line: 9),
            Marking(path: path("M117.5 72.1 C118.3 77 104.1 83.6 85.6 86.9 C67.1 90.1 51.4 88.8 50.5 83.9 C49.7 79 63.9 72.4 82.4 69.1 C100.9 65.9 116.6 67.2 117.5 72.1 Z"), color: 0xffffff, opacity: 0.6, blur: 9),
            Marking(path: path("M59 152 C59 157.5 51.4 162 42 162 C32.6 162 25 157.5 25 152 C25 146.5 32.6 142 42 142 C51.4 142 59 146.5 59 152 Z"), color: 0xff9a8a, opacity: 0.7, blur: 4),
            Marking(path: path("M205 152 C205 157.5 197.4 162 188 162 C178.6 162 171 157.5 171 152 C171 146.5 178.6 142 188 142 C197.4 142 205 146.5 205 152 Z"), color: 0xff9a8a, opacity: 0.7, blur: 4),
            Marking(path: path("M103 149 C107.8 159.2 122.2 159.2 127 149"), color: 0x2b5a2e, line: 5),
            Marking(path: path("M60 88 C62 84 66 82 70 82 M170 88 C168 84 164 82 160 82"), color: 0x6aa843, line: 4, opacity: 0.8),
        ],
        paws: .mitten, tail: .none
    )

    /// A path written in this file; the tests parse every one of them.
    private static func path(_ text: String) -> CGPath {
        do { return try SVGPath.parse(text) } catch { preconditionFailure("\(error) in \(text)") }
    }
}
